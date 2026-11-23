Class {
	#name : 'GtkSameThreadRunnerTest',
	#superclass : 'TestCase',
	#category : 'Gtk-Tests-Widget',
	#package : 'Gtk-Tests',
	#tag : 'Widget'
}

{ #category : 'tests' }
GtkSameThreadRunnerTest >> testForCallbackUsesTheGILCallbackWorker [

	| callbackRunner |
	TFGILMainThreadRunner isAvailable ifFalse: [ ^ self skip ].

	callbackRunner := GtkSameThreadRunner uniqueInstance forCallback.
	self assert: (callbackRunner isKindOf: TFCallbackWorkerProxy).
	self assert: callbackRunner ownerRunner == TFGILMainThreadRunner uniqueInstance
]
