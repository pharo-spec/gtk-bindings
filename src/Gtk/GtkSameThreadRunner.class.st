Class {
	#name : 'GtkSameThreadRunner',
	#superclass : 'TFSameThreadRunner',
	#category : 'Gtk-App-Experimental',
	#package : 'Gtk',
	#tag : 'App-Experimental'
}

{ #category : 'accessing' }
GtkSameThreadRunner >> forCallback [
	"GTK callouts are delivered by the installed main-thread runner. Use the
	 global gMainThreadRunner when it is a GIL runner: the GTK engine may install
	 GGILMainThreadRunner (a TFGILMainThreadRunner subclass) there, and callback
	 bookkeeping must return to that exact instance. Using the base-class
	 singleton pushes and pops on different runner stacks."

	| runner |
	runner := Smalltalk at: #gMainThreadRunner ifAbsent: [ nil ].
	(runner notNil and: [ runner isKindOf: TFGILMainThreadRunner ])
		ifTrue: [ ^ runner forCallback ].

	^ super forCallback
]

{ #category : 'invoking' }
GtkSameThreadRunner >> invokeFunction: function withArguments: aCollection [

	logger trace: function functionName.

	^ super
		invokeFunction: function
		withArguments: aCollection
]
