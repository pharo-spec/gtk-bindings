"
Event loop for Gtk4
"
Class {
	#name : 'GtkRunLoop',
	#superclass : 'GRunLoop',
	#instVars : [
		'callerProcess',
		'context',
		'runProcess',
		'mutex'
	],
	#category : 'Gtk-Application',
	#package : 'Gtk',
	#tag : 'Application'
}

{ #category : 'deferring - gtk' }
GtkRunLoop >> asyncDefer: aBlock [

	GQueueIdle uniqueInstance idleAdd: aBlock
]

{ #category : 'accessing' }
GtkRunLoop >> callbackEnter [

	TFProcessLocalWorker worker: self naturalRunner.
	super callbackEnter
]

{ #category : 'accessing' }
GtkRunLoop >> callerProcess [

	^ callerProcess
]

{ #category : 'running' }
GtkRunLoop >> cleanUpFinalizationRegistry [
	
	logger trace.
	GExternalResourceManager reset
]

{ #category : 'running' }
GtkRunLoop >> cleanUpOldProcesses [

	logger trace.
	"clean up gtk4 run loop possible remainings (this may happen on certain 
	 exit conditions)"
	Processor allProcesses 
		select: [ :each | each name beginsWith: 'Gtk4' ]
		thenDo: [ :each | each terminate ]

]

{ #category : 'running' }
GtkRunLoop >> cleanUpQueue [

	logger trace.
	GQueueIdle uniqueInstance reset
]

{ #category : 'deferring - gtk' }
GtkRunLoop >> defer: aBlock [

	^ self shouldExecuteDirectly
		ifTrue: [ aBlock value ]
		ifFalse: [ self forceDefer: aBlock ]
]

{ #category : 'deferring - system' }
GtkRunLoop >> enterSystem: aBlock [

	self isInCallback 
		ifTrue: [ super enterSystem: aBlock ]
		ifFalse: [ aBlock value ]
]

{ #category : 'private' }
GtkRunLoop >> forceDefer: aBlock [
	| sem result |

	self shouldExecuteDirectly ifTrue: [ ^ aBlock value ].
	callerProcess := Processor activeProcess.
	sem := Semaphore new.
	mutex critical: [
		GQueueIdle uniqueInstance idleAdd: [
			result := [
				aBlock
					on: Exception
					fork: [ :e |
						logger error: e.
						e pass ] ]
				ensure: [ sem signal ] ] ].
	sem wait.
	callerProcess := nil.
	^ result
]

{ #category : 'initialization' }
GtkRunLoop >> initialize [

	super initialize.
	mutex := Mutex new
]

{ #category : 'private - installing' }
GtkRunLoop >> installRunLoop [

	logger info: 'Installing Gtk4 event loop'. 

	context := GMainContext default.
	context acquire
		ifFalse: [ self error: 'I cannot acquire the main context' ].	
	
	runProcess := [
		TFProcessLocalWorker worker: gMainThreadRunner. 
		[ running ] whileTrue: [ 
			[ context iteration: true ]
			on: Error 
			do: [ :e | 
				"this can happen (afaik) just on reinitiating the environment in a bad state 
				 (with a call being send to GTK)"
				logger error: e ].
			Processor yield ].
		context release.	
		logger info: 'Gtk4 event loop ended'.
	] 
	forkAt: Processor lowIOPriority
	named: 'Gtk4 event loop'
]

{ #category : 'testing' }
GtkRunLoop >> isRunning [

	^ running 
		and: [ runProcess notNil 
		and: [ runProcess isTerminated not ] ]
]

{ #category : 'accessing' }
GtkRunLoop >> naturalRunner [

	^ gMainThreadRunner
]

{ #category : 'running' }
GtkRunLoop >> preInstallRunLoop [ 

	logger trace.

	self cleanUpQueue.
	self cleanUpFinalizationRegistry.
	self cleanUpOldProcesses
]

{ #category : 'testing' }
GtkRunLoop >> shouldExecuteDirectly [
	"Only execute directly on the GIL worker thread or in the GQueueIdle process.
	 A forked process may inherit isInCallback = true from its parent but is not
	 on the GTK thread; it must defer."
	^ self naturalRunner isInGILWorkerContext
		or: [ GQueueIdle uniqueInstance isProcessingQueue ]
]

{ #category : 'private - installing' }
GtkRunLoop >> uninstallRunLoop [

	self forceDefer: [ running := false ]
]
