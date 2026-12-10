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
		'processing',
		'processingProcess'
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
	"G_PRIORITY_DEFAULT_IDLE = 200, is the 'default', but it creates problems in Windows.
	 G_PRIORITY_HIGH_IDLE = 100, is the high priority for idle... and makes Windows work fine. We will try this."

	self ffiCall: #(void g_idle_add_full(
		gint 100, 
		GCallback aCallback, 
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
	logger trace: aBlock.
	queue nextPut: aBlock.
	self queueIdleAction
]

{ #category : 'initialization' }
GQueueIdle >> initialize [
	super initialize.
	queue := WaitfreeQueue new.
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
    ^ processing == true and: [ processingProcess == Processor activeProcess ]
]

{ #category : 'private' }
GQueueIdle >> maybeInstallGILDetachPollFunction [

	(Smalltalk commandLine arguments includes: '--gil-callback-detach=hybrid') ifFalse: [ ^ self ].
	self gMainContextSetPollFunc:
		(ExternalAddress loadSymbol: 'worker_detaching_g_main_context_poll')
]

{ #category : 'private - diagnostics' }
GQueueIdle >> mutexCritical: aBlock label: aLabel [
	(OSEnvironment current at: 'PULSAR_GIL_LOCK_DIAG' ifAbsent: [ '0' ]) = '1'
		ifFalse: [ ^ processMutex critical: aBlock ].

	^ [ processMutex critical: aBlock ]
		ensure: [ self traceMutex: 'unwound' label: aLabel ]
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
	| action processed previousProcessing previousProcess |
	
	previousProcessing := processing.
	previousProcess := processingProcess.
	processing := true.
	processingProcess := Processor activeProcess.
	
	[	
		processed := 0.
	 	[ processed < 500 and: [ (action := queue nextOrNil) notNil ] ]
		whileTrue: [ 
			action value. 
			processed := processed + 1.
			Processor yield ] ]
	ensure: [
		processing := previousProcessing.
		processingProcess := previousProcess ].
	
	^ false
]

{ #category : 'processing' }
GQueueIdle >> queueIdleAction [
	self ensureFunction.
	self gIdleAddFull: function
]

{ #category : 'accessing' }
GQueueIdle >> reset [
	queue := WaitfreeQueue new.
	pending := false.
	processing := false.
	processingProcess := nil.
	mainContext := nil.
	function := nil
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
