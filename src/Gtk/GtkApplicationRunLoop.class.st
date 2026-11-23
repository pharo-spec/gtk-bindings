"
A run loop for a Pharo-hosted GTK application whose event dispatch is owned by `GtkApplication`.

Unlike the other run loops in the `GRunLoop`/`GtkRunLoop` family, which iterate a `GMainContext` from a Pharo process, this one pumps nothing itself: installing it is intentionally a no-op, because `GtkApplicationEngine` starts a `GtkApplication` and `g_application_run` keeps the GTK loop alive for as long as the application runs. The loop exists so the engine and the rest of the framework can treat that application-owned loop through the common run-loop protocol (`start`, `stop`, `defer:`, `isRunning`).

The `running` flag is the authoritative state. The engine sets it when the application run begins and on activation, clears it when the run ends, and `GEngine` reports itself running exactly when this flag is set. Stopping the loop only clears the flag; it does not stop the `GtkApplication`, which remains the engine's responsibility.

GTK callbacks arrive on the thread that runs GTK, so calls issued from inside a callback are executed directly on that thread, without a deferral or a GIL handoff. Calls issued outside a callback go through the main-thread runner installed by the engine (`GMainThreadRunner`, or `GGILMainThreadRunner` on GIL-capable VMs).

Normally you do not create instances: `GtkApplicationEngine` builds the loop for the engine that owns it, and the loop keeps a back-reference to that engine. One loop belongs to one engine.

While an application is running:

```smalltalk
GRunLoop current isRunning
```

See `GtkApplicationEngine` for creation and lifecycle, and the `GMainThreadRunner` class comment for how GTK calls are dispatched while the loop is active.
"
Class {
	#name : 'GtkApplicationRunLoop',
	#superclass : 'GtkRunLoop',
	#instVars : [
		'engine'
	],
	#category : 'Gtk-App-Experimental',
	#package : 'Gtk',
	#tag : 'App-Experimental'
}

{ #category : 'accessing' }
GtkApplicationRunLoop >> callbackEnter [
	"Execute GTK calls issued from a callback on the GTK thread itself:
	 they are already on the main thread, so they do not need a GIL handoff
	 or the callback-return transport."
	TFProcessLocalWorker worker: GtkSameThreadRunner uniqueInstance.
	inCallback := true
]

{ #category : 'accessing' }
GtkApplicationRunLoop >> engine [

	^ engine
]

{ #category : 'accessing' }
GtkApplicationRunLoop >> engine: anEngine [

	engine := anEngine
]

{ #category : 'private - installing' }
GtkApplicationRunLoop >> installRunLoop [
	"this will be run in GtkApplicationEngine"
]

{ #category : 'testing' }
GtkApplicationRunLoop >> isRunning [

	^ running
]

{ #category : 'accessing' }
GtkApplicationRunLoop >> naturalRunner [

	^ gMainThreadRunner
]

{ #category : 'accessing' }
GtkApplicationRunLoop >> running: aBoolean [

	running := aBoolean
]
