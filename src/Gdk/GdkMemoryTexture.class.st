"
https://docs.gtk.org/gdk4/ctor.MemoryTexture.new.html
"
Class {
	#name : 'GdkMemoryTexture',
	#superclass : 'GdkTexture',
	#classInstVars : [
		'mutex'
	],
	#category : 'Gdk-Texture',
	#package : 'Gdk',
	#tag : 'Texture'
}

{ #category : 'instance creation' }
GdkMemoryTexture class >> fromForm: aForm inApplication: anApplication [ 
	"Return a cached GdkPaintable for this form, storing it in the application properties."
	
	mutex ifNil: [ mutex := Mutex new ].
	^ mutex critical: [
		| cache paintable size |
		
		cache := anApplication 
			propertyAt: #gtkPaintablesByForm 
			ifAbsentPut: [ IdentityDictionary new ].

		cache 
			at: aForm
			ifAbsentPut: [
				paintable := aForm asGdkPaintable.
				size := aForm width @ aForm height.
				paintable computeConcreteSize: size defaults: size.
				paintable ] ]
]

{ #category : 'instance creation' }
GdkMemoryTexture class >> fromSurface: aSurface [
	| bytes dataPtr |

	logger trace.

	aSurface getHandle isNullOrNil
		ifTrue: [ self error: 'Cannot create a GDK texture from a dead cairo surface' ].
	dataPtr := aSurface getDataPtr.
	dataPtr isNullOrNil
		ifTrue: [ self error: 'Cannot create a GDK texture from a surface without pixel data' ].
	
	bytes := GBytes newData: dataPtr size: aSurface privateHeight * aSurface stride.
	
	^ [ self 
			newWidth: aSurface width 
			height: aSurface privateHeight
			format: GdkMemoryFormat GDK_MEMORY_DEFAULT
			bytes: bytes
			stride: aSurface stride ]
		ensure: [ 
			bytes unref ]	
]

{ #category : 'private' }
GdkMemoryTexture class >> gdkNewWidth: width height: height format: memoryFormat bytes: bytes stride: stride [

	self ffiCall: #(GdkMemoryTexture *gdk_memory_texture_new (
  int width,
  int height,
  GdkMemoryFormat memoryFormat,
  GBytes* bytes,
  gsize stride))
]

{ #category : 'instance creation' }
GdkMemoryTexture class >> newUnownedWidth: width height: height format: memoryFormat bytes: bytes stride: stride [

	^ (self 
		gdkNewWidth: width 
			height: height 
			format: memoryFormat 
			bytes: bytes 
			stride: stride)
		initializeUnowned
]

{ #category : 'instance creation' }
GdkMemoryTexture class >> newWidth: width height: height format: memoryFormat bytes: bytes stride: stride [

	^ (self 
		gdkNewWidth: width 
			height: height 
			format: memoryFormat 
			bytes: bytes 
			stride: stride)
		initialize
]
