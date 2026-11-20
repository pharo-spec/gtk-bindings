"
I am the main-thread runner used by GTK application run loops. GTK calls are expected to run on the thread that owns the GTK main context; `TFGILMainThreadRunner` provides that forwarding (including GIL support), and I add a diagnostic check for calls made while the run loop is active but outside a callback.

The check is advisory. When `GRunLoop current` is running and should not execute directly, I print a warning naming the function and then forward the invocation to `super`, so the call still reaches GTK. That makes me useful when investigating unexpected GTK calls coming from Pharo processes while the event loop is running.

I am a singleton, obtained through `GMainThreadRunner uniqueInstance`. `GtkRunLoop` and `GtkApplicationRunLoop` answer me from `naturalRunner`, so `GtkApplicationEngine` selects me automatically for GTK calls; direct installation is only needed when setting up a process-local worker by hand.

Example:

```smalltalk
GtkApplicationEngine new run
```

The application engine selects this runner through its run loop, and GTK calls made while the application runs are dispatched on the main thread.
"
Class {
	#name : 'GMainThreadRunner',
	#superclass : 'TFMainThreadRunner',
	#classVars : [
		'WarnOutsideCallback',
		'WarnOutsideCallbackSession'
	],
	#category : 'GObject-Base',
	#package : 'GObject',
	#tag : 'Base'
}

{ #category : 'debugging' }
GMainThreadRunner class >> shouldWarnOutsideCallback [
	"Answer whether GTK calls made outside a callback while the run loop is active
	should be reported. Read once per session from PULSAR_GTK_OUTSIDE_CALLBACK_WARN."

	WarnOutsideCallbackSession == Smalltalk session ifFalse: [
		WarnOutsideCallback := (OSEnvironment current
			at: 'PULSAR_GTK_OUTSIDE_CALLBACK_WARN'
			ifAbsent: [ '0' ]) = '1'.
		WarnOutsideCallbackSession := Smalltalk session ].
	^ WarnOutsideCallback
]

{ #category : 'system startup' }
GMainThreadRunner class >> useGlobal [
	<script>
	
	Smalltalk at: #gMainThreadRunner put: self uniqueInstance
]

{ #category : 'invoking' }
GMainThreadRunner >> invokeFunction: function withArguments: aCollection [

	logger trace: function functionName.

	GMainThreadRunner shouldWarnOutsideCallback
		ifTrue: [
			(GRunLoop current isNotNil
				and: [ GRunLoop current isRunning
				and: [ GRunLoop current shouldExecuteDirectly not ] ])
				ifTrue: [
					('=== WARNING: Attempt to write in main thread outside a callback = ', function functionName, ' ===') printToStdout.
					thisContext printToStdout.
					'===' printToStdout ] ].

	^ super
		invokeFunction: function
		withArguments: aCollection
]
