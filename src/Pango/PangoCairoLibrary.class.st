"
I'm a library to add bindings with pango-cairo.
"
Class {
	#name : 'PangoCairoLibrary',
	#superclass : 'FFILibrary',
	#instVars : [
		'runner'
	],
	#category : 'Pango-Base',
	#package : 'Pango',
	#tag : 'Base'
}

{ #category : 'accessing' }
PangoCairoLibrary >> calloutAPIClass [ 

	^ TFCalloutAPI
]

{ #category : 'accessing platform' }
PangoCairoLibrary >> macLibraryName [

	^ GMacLibraryFinder findLibrary: 'libpangocairo-1.0.0.dylib'

]

{ #category : 'accessing' }
PangoCairoLibrary >> runner [
	
	^ runner ifNil: [ 
		runner := TFProcessLocalWorker new 
			defaultWorker: GObjectLibrary naturalRunner;
			yourself ]
]

{ #category : 'accessing platform' }
PangoCairoLibrary >> unix32LibraryName [ 

	^ '/usr/lib/i386-linux-gnu/libpangocairo-1.0.so.0'
]

{ #category : 'accessing platform' }
PangoCairoLibrary >> unix64LibraryName [ 

	GObjectLibrary isDebug ifTrue: [ ^ '/home/esteban/jhbuild/install/lib/libpangocairo-1.0.so' ]. 
	^ FFIUnix64LibraryFinder findLibrary: 'libpangocairo-1.0.so'
]

{ #category : 'accessing platform' }
PangoCairoLibrary >> win32LibraryName [

	^ 'libpangocairo-1.0-0.dll'
]
