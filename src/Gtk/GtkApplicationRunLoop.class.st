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
