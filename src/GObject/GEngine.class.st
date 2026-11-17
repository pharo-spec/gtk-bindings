"
The entry point for any Gtk application. 
A GEngine sets up all required elements to make everything run: 
- it handles the event loop
- it keeps open windows
"
Class {
	#name : 'GEngine',
	#superclass : 'Object',
	#instVars : [
		'runLoop',
		'windowRegistry',
		'shutdownRegistry',
		'disposeRegistry',
		'disposeCallback',
		'finalizeCallbackCallback',
		'modelDestroyCallback',
		'callbackRegistry',
		'callbackRegistryMutex'
	],
	#classVars : [
		'Current'
	],
	#pools : [
		'GObjectTypes'
	],
	#category : 'GObject-Base',
	#package : 'GObject',
	#tag : 'Base'
}

{ #category : 'private' }
GEngine class >> availableEngineClass [

	^ GEngine allSubclasses detect: [ :each | each isAvailable ]
]

{ #category : 'accessing' }
GEngine class >> current [
	^ Current
]

{ #category : 'accessing' }
GEngine class >> ensureEngine [

	self isRunning ifTrue: [ ^ self current ].
	"self ensureVersion."
	^ self availableEngineClass new
]

{ #category : 'accessing' }
GEngine class >> ensureRunning [

	"already running"
	self isRunning ifTrue: [ ^ self current ].
	"already instance but not running"
	self current ifNotNil: [ ^ self current run ].
	"we need to instantiate and run"
	^ self ensureEngine run
]

{ #category : 'testing' }
GEngine class >> isAvailable [

	^ false
]

{ #category : 'testing' }
GEngine class >> isRunning [ 
	
	^ self current isNotNil 
		and: [ self current isRunning ]
]

{ #category : 'private' }
GEngine class >> reset [
	<script>

	Current ifNil: [ ^ self ].
	Current stop.
	Current := nil.
	self flag: #TODO. "I'm placing this here, not sure is the right place but for now it works"
	GDestroyAnnouncement reset.
]

{ #category : 'system startup' }
GEngine class >> shutDown: quitting [
	"ensure Gtk3 is stop when shutting down"

	Current ifNil: [ ^ self ].
	Current shutDown: quitting.
	"WARNING: Do not NIL Current! This is needed to keep track of the open windows (otherwise 
	 they will be closed/will crash/will put you in a world of suffering."
]

{ #category : 'system startup' }
GEngine class >> startUp: resuming [
	
	resuming ifTrue: [ 
		Current := nil.
		self flag: #TODO. "I'm placing this here, not sure is the right place but for now it works"
		GDestroyAnnouncement reset ].
	
	Current ifNil: [ ^ self ].
	Current startUp: resuming
]

{ #category : 'private - dispose' }
GEngine >> disposeCallback [

	^ disposeCallback ifNil: [ 
		disposeCallback := GCallback
			signature: #(void (void *data, void *object)) 
			block: [ :data :object | self disposeObject: data ] ]
]

{ #category : 'private - dispose' }
GEngine >> disposeObject: aHandle [
	| gObject |

	logger trace: aHandle. 

	gObject := disposeRegistry at: aHandle ifAbsent: [ nil ].
	gObject ifNil: [ ^ self ].
	
	[ gObject finalizedOnGtk ]
	ensure: [ 
		disposeRegistry removeKey: aHandle.
		aHandle beNull ]
]

{ #category : 'accessing' }
GEngine >> disposeRegistry [

	^ disposeRegistry
]

{ #category : 'system startup' }
GEngine >> ensureRunLoop [

	self subclassResponsibility
]

{ #category : 'registry' }
GEngine >> finalizeCallbackCallback [
	"a callback to finalize callbacks"

	^ finalizeCallbackCallback ifNil: [ 
		finalizeCallbackCallback := GCallback
			signature: #(void (void *data, void *closure)) 
			block: [ :data :object | self unregisterCallbackData: data ] ]
]

{ #category : 'initialization' }
GEngine >> initialize [

	super initialize.
	windowRegistry := IdentitySet new.
	shutdownRegistry := Set new.
	callbackRegistry := IdentityDictionary new.
	callbackRegistryMutex := Mutex new.
	"This is a regular dictionary and not a weak value because I actually need to 
	 keep a string reference to it until it is destroyed at gtk side."
	disposeRegistry := SmallDictionary new.
	runLoop := self ensureRunLoop
]

{ #category : 'testing' }
GEngine >> isRunning [ 

	^ runLoop isRunning
]

{ #category : 'testing' }
GEngine >> isWindowRegistered: aWindow [ 

	^ windowRegistry includes: aWindow
]

{ #category : 'registry' }
GEngine >> modelDestroyCallback [

	^ modelDestroyCallback ifNil: [
		modelDestroyCallback := GCallback
			signature: #(void (gpointer data))
			block: [ :data |
				| callbackAddress |
				callbackAddress := data asInteger.
				GRunLoop asyncDefer: [ self unregisterCallbackData: callbackAddress ] ] ]
]

{ #category : 'accessing' }
GEngine >> naturalRunner [

	^ self subclassResponsibility
]

{ #category : 'registry' }
GEngine >> registerCallback: aCallback [
	
	logger trace: aCallback.
	
	callbackRegistryMutex critical: [
		callbackRegistry 
			at: aCallback thunk asInteger 
			put: aCallback.
		FFIExternalResourceManager removeResource: aCallback ]
]

{ #category : 'registry' }
GEngine >> registerObjectDispose: aGObject [

	logger trace: aGObject.
	disposeRegistry at: aGObject getHandle put: aGObject.
	aGObject 
		weakRef: self disposeCallback
		data: aGObject getHandle
]

{ #category : 'registry' }
GEngine >> registerShutdown: anObject [
	"Some objects need special shutdown action *before* going out. 
	 (This is the case, for example, of the GtkFormView used in OSGtkFormRenderer).
	 You can subscribe those objects here, and they will be called *before* shutting down 
	 the run loop.
	 BEWARE: object needs to implement #prepareForShutdown methiod"

	shutdownRegistry add: anObject
]

{ #category : 'registry' }
GEngine >> registerWindow: aWindow [

	windowRegistry add: aWindow.
	GWindowRegisterAnnouncement emitWidget: aWindow	
]

{ #category : 'accessing' }
GEngine >> resourceManager [

	^ GExternalResourceManager uniqueInstance
]

{ #category : 'running' }
GEngine >> run [
	Current ifNotNil: [ Current stop ].
	Current := self.
	self start
]

{ #category : 'accessing' }
GEngine >> runLoop [

	^ runLoop
]

{ #category : 'system startup' }
GEngine >> shutDown: quitting [

	quitting ifFalse: [ ^ self ].	
	self isRunning ifFalse: [ ^ self ].

	"process shutdown *before* shutting down runloop, because actions may need 
	 some gtk side actions"
	runLoop defer: [ 
		shutdownRegistry do: [ :each | each prepareToShutdown ] ].
	runLoop stop
]

{ #category : 'private - running' }
GEngine >> start [

	self subclassResponsibility
]

{ #category : 'system startup' }
GEngine >> startUp: resuming [

	resuming ifTrue: [ 
		"This should not be reached anyway, since Current is niled on class side startUp"
		^ self ]. 
	runLoop start
]

{ #category : 'private - running' }
GEngine >> stop [

	self subclassResponsibility
]

{ #category : 'running' }
GEngine >> suspendRunLoopWhile: aBlock [

	self stop.
	^ aBlock ensure: [ self start ]
]

{ #category : 'registry' }
GEngine >> unregisterCallbackData: aData [

	logger trace: aData.

	callbackRegistryMutex critical: [
		| callbackToDispose |
		callbackToDispose := callbackRegistry 
			removeKey: aData asInteger 
			ifAbsent: [ nil ].
		callbackToDispose ifNotNil: [ 
			TFCallback finalizeResourceData: callbackToDispose backendCallback callbackData ] ]
]

{ #category : 'registry' }
GEngine >> unregisterWindow: aWindow [

	GWindowUnregisterAnnouncement emitWidget: aWindow.
	windowRegistry 
		remove: aWindow 
		ifAbsent: [ ]
]

{ #category : 'accessing' }
GEngine >> windowByHandle: aHandle [ 
	| numberHandle |

	numberHandle := aHandle asInteger.
	^ windowRegistry 
		detect: [ :each | each getHandle asInteger = numberHandle ] 
		ifNone: [ nil ]
]

{ #category : 'accessing' }
GEngine >> windowRegistry [

	^ windowRegistry
]
