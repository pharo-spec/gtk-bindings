Class {
	#name : 'GMainThreadRunner',
	#superclass : 'TFMainThreadRunner',
	#category : 'GObject-Base',
	#package : 'GObject',
	#tag : 'Base'
}

{ #category : 'instance creation' }
GMainThreadRunner class >> uniqueInstance [
	uniqueInstance ifNil: [ uniqueInstance := self new ].
	uniqueInstance configureForCurrentMainThreadWorker.
	^ uniqueInstance
]

{ #category : 'configuring' }
GMainThreadRunner >> configureForCurrentMainThreadWorker [
	self isNull ifTrue: [
		^ self configureGILWorker: self class hasMainThreadGILWorker ].
	^ self
]

{ #category : 'initialization' }
GMainThreadRunner >> initialize [
	super initialize.
	self configureForCurrentMainThreadWorker
]

{ #category : 'executing' }
GMainThreadRunner >> invokeFunction: function withArguments: aCollection [

	logger trace: function functionName. 
	
	self flag: #REMOVEME. "This is temporal, and of course imposes some penalties"
	(GRunLoop current isNotNil 
		and: [ GRunLoop current isRunning 
		and: [ GRunLoop current isInCallback not ] ])
		ifTrue: [ 
			('WARNING: Attempt to write in main thread outside a callback = ', function functionName) printToStdout.
			"thisContext printToStdout" ].

	^ super 
		invokeFunction: function 
		withArguments: aCollection
]
