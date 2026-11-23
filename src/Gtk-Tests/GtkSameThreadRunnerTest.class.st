Class {
	#name : 'GtkSameThreadRunnerTest',
	#superclass : 'TestCase',
	#category : 'Gtk-Tests-Widget',
	#package : 'Gtk-Tests',
	#tag : 'Widget'
}

{ #category : 'tests' }
GtkSameThreadRunnerTest >> testForCallbackUsesTheInstalledGILCallbackWorker [

	| callbackRunner globalRunner |
	TFGILMainThreadRunner isAvailable ifFalse: [ ^ self skip ].

	globalRunner := Smalltalk at: #gMainThreadRunner ifAbsent: [ nil ].
	(globalRunner notNil and: [ globalRunner isKindOf: TFGILMainThreadRunner ])
		ifFalse: [ ^ self skip ].

	callbackRunner := GtkSameThreadRunner uniqueInstance forCallback.
	self assert: (callbackRunner isKindOf: TFCallbackWorkerProxy).
	self assert: callbackRunner ownerRunner == globalRunner
]
