Class {
	#name : 'GtkSameThreadRunner',
	#superclass : 'TFSameThreadRunner',
	#category : 'Gtk-App-Experimental',
	#package : 'Gtk',
	#tag : 'App-Experimental'
}

{ #category : 'accessing' }
GtkSameThreadRunner >> forCallback [
	"GTK callouts are delivered by the GIL main-thread worker when the VM runs
	 with --gil-worker, so their callbacks must be delivered by that worker too.
	 Answer its callback proxy, which owns the callback bookkeeping. Without a
	 GIL main-thread worker, keep the normal same-thread callback runner."

	TFGILMainThreadRunner isAvailable ifTrue: [
		^ TFGILMainThreadRunner uniqueInstance forCallback ].

	^ super forCallback
]

{ #category : 'invoking' }
GtkSameThreadRunner >> invokeFunction: function withArguments: aCollection [

	logger trace: function functionName.

	^ super
		invokeFunction: function
		withArguments: aCollection
]
