"
I am a special class made to insert callbacks into the idle action. 
I exist because while running on main thread, gtk will execute gtk_main who will take over the thread. To insert commands, we need to add a call to one of the idle functions (see my implemented methods and senders to it for details)
"
Class {
	#name : 'GQueueIdle',
	#superclass : 'GLibLibrary',
	#instVars : [
		'queue',
		'function',
		'pending',
		'mainContext',
		'processMutex',
		'processing'
	],
	#category : 'GLib-Library',
	#package : 'GLib',
	#tag : 'Library'
}

{ #category : 'private' }
GQueueIdle >> ensureFunction [

	(function isNil or: [ function thunk isNullOrNil ]) ifFalse: [ ^ self ].
	function := self newFunction.
	
	logger trace: function
]

{ #category : 'private' }
GQueueIdle >> ensureMainContext [

	mainContext isNullOrNil ifFalse: [ ^ self ].
	mainContext := GMainContext default.
	
	logger trace: mainContext
]

{ #category : 'private' }
GQueueIdle >> gIdleAddFull: aCallback [

	self ffiCall: #(void g_idle_add_full(
		gint 200 "G_PRIORITY_DEFAULT_IDLE", 
		GCallback aCallback, 
		NULL, 
		NULL))
]

{ #category : 'private' }
GQueueIdle >> gIdleAddFullHandle: anAddress [

	self ffiCall: #(void g_idle_add_full(
		gint 200 "G_PRIORITY_DEFAULT_IDLE", 
		void *anAddress, 
		NULL, 
		NULL))
]

{ #category : 'private' }
GQueueIdle >> gMainContextInvoke: aCallback [

	self ffiCall: #(void g_main_context_invoke_full(
		GMainContext *mainContext, 
		gint 0 "G_PRIORITY_DEFAULT", 
		GCallback aCallback, 
		NULL, 
		NULL))
]

{ #category : 'private' }
GQueueIdle >> gMainContextSetPollFunc: aCallback [

	self ffiCall: #(void g_main_context_set_poll_func(
		GMainContext *mainContext,
		GCallback aCallback))
]

{ #category : 'private' }
GQueueIdle >> gTimeoutAddFullHandle: aCallback milliseconds: milliseconds [

	self ffiCall: #(void g_timeout_add_full(
		gint 200 "G_PRIORITY_DEFAULT_IDLE",
		guint milliseconds,
		GCallback aCallback,
		NULL,
		NULL))
]

{ #category : 'processing' }
GQueueIdle >> idleAdd: aBlock [
	| shouldQueueIdle |

	logger trace: aBlock.

	processMutex critical: [
		queue add: aBlock.
		shouldQueueIdle := pending not and: [ processing not ] ].
	shouldQueueIdle ifTrue: [
		self queueIdleAction ]
]

{ #category : 'accessing' }
GQueueIdle >> idleAddDetachActivationFor: aRunner [

	self ensureMainContext.
	self gIdleAddFullHandle: aRunner primitiveGetActivatePendingGILWorkerDetachInnerAddress
]

{ #category : 'initialization' }
GQueueIdle >> initialize [

	super initialize.
	processMutex := Mutex new.
	queue := OrderedCollection new: 500.
	pending := false.
	processing := false
]

{ #category : 'private' }
GQueueIdle >> invokeAction [

	pending ifTrue: [ ^ self ].
	queue ifEmpty: [ ^ self ].
	pending := true.	
	self ensureFunction.
	self ensureMainContext.
	self gMainContextInvoke: function
]

{ #category : 'testing' }
GQueueIdle >> isProcessingQueue [

	^ processing == true
]

{ #category : 'private' }
GQueueIdle >> maybeInstallGILDetachPollFunction [

	(Smalltalk commandLine arguments includes: '--gil-callback-detach=hybrid') ifFalse: [ ^ self ].
	self gMainContextSetPollFunc:
		(ExternalAddress loadSymbol: 'worker_detaching_g_main_context_poll')
]

{ #category : 'private' }
GQueueIdle >> newFunction [
	
	^ GSourceFunc new
	 	signature: #(guint (void *data))
		block: [ :data |
			self processQueue
				ifTrue: [ 1 ]
				ifFalse: [ 0 ] ]
]

{ #category : 'processing' }
GQueueIdle >> processQueue [
	| queuedBlocks shouldScheduleNext |

	processMutex critical: [
		queue ifEmpty: [
			pending := false.
			^ false ].
		queuedBlocks := queue copy.
		queue removeAll.
		processing := true ].

	logger trace: queuedBlocks size.

	[ queuedBlocks do: #value  ]
	ensure: [
		processMutex critical: [
		processing := false.
		pending := false.
		shouldScheduleNext := queue isNotEmpty ].

	"if anything entered the queue while processing, enqueue a new idle action"
	shouldScheduleNext ifTrue: [ self queueIdleAction ] ].

	^ false
]

{ #category : 'processing' }
GQueueIdle >> queueIdleAction [
	| shouldSchedule |

	processMutex critical: [
		(pending or: [ queue isEmpty ]) ifTrue: [ ^ self ].
		pending := true.
		shouldSchedule := true ].

	shouldSchedule ifTrue: [
		self ensureMainContext.
		self ensureFunction.
		self gIdleAddFull: function ]
]

{ #category : 'accessing' }
GQueueIdle >> reset [

	processMutex critical: [ 
		queue removeAll.
		pending := false.
		processing  := false.
		mainContext := nil.
		function := nil ]
]

{ #category : 'accessing platform' }
GQueueIdle >> runner [

	^ GtkSameThreadRunner uniqueInstance
]

{ #category : 'accessing' }
GQueueIdle >> timeoutAddDetachActivationFor: aRunner milliseconds: milliseconds [

	self ensureMainContext.
	self
		gTimeoutAddFullHandle: aRunner primitiveGetActivatePendingGILWorkerDetachInnerAddress
		milliseconds: milliseconds
]
