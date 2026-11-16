Class {
	#name : 'BaselineOfGtk',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfGtk',
	#package : 'BaselineOfGtk'
}

{ #category : 'baseline' }
BaselineOfGtk >> baseline: spec [
	<baseline>

	spec
		for: #common
		do: [ 
			spec postLoadDoIt: #postLoad.

			self lightLogger: spec.
			
			spec
				"this is GLib, but refering to a baseline in same repository is not correctly 
				 supported right now in metacello, so we are forced to duplicate. 
				 BEWARE: If you modify something here, you may want to check and modify 
				 BaselineOfGLib too."
				"GLib"
				package: 'GObject' with: [ spec requires: #('LightLogger') ];
				package: 'GLib' with: [ spec requires: #('GObject') ];
				package: 'GLib-IO' with: [ spec requires: #('GLib') ];
				"Gdk"
				package: 'Gdk' with: [ spec requires: #('GObject') ];
				package: 'Pango' with: [ spec requires: #('GObject' 'GLib') ];
				package: 'Gtk' with: [ spec requires: #('GObject' 'GLib' 'GLib-IO' 'Gdk' 'Pango') ];
				"code"
				package: 'GtkSourceView' with: [ spec requires: #('Gtk') ];
				package: 'Gtk-Shortcuts' with: [ spec requires: #('Gtk') ];
				"morphic"
				package: 'Gtk-FreeType' with: [ spec requires: #('Gtk') ];
				package: 'Gtk-Morphic' with: [ spec requires: #('Gtk-FreeType' 'Gtk') ];
				package: 'Gtk-Morphic-UIManager' with: [ spec requires: #('Gtk-Morphic') ];
				"testing"
				package: 'Gtk-Tests' with: [ spec requires: 'Gtk' ];
				"utils"
				package: 'Gtk-Utils' with: [ spec requires: 'Gtk' ];
				"testing morphic"
				package: 'Gtk-Morphic-Tests' with: [ spec requires: 'Gtk-Morphic' ] ];
				"pango standalone engine and tests"
				package: 'PangoStandaloneEngine' with: [ spec requires: #('GObject') ];
				package: 'PangoStandaloneEngine-Test' with: [ spec requires: #('PangoStandaloneEngine') ].

		spec group: 'Core' with: #('Pango' 'GLib' 'Gtk').
		spec group: 'GIO' with: #('GLib' 'GLib-IO').
		spec group: 'Code' with: #('Core' 'GtkSourceView').
		spec group: 'Morphic' with: #('Core' 'Gtk-FreeType' 'Gtk-Morphic' 'Gtk-Morphic-UIManager').
		spec group: 'Tests' with: #('Gtk-Tests').
		spec group: 'MorphicTests' with: #('Gtk-Morphic-Tests').
		
		spec group: 'Base' with: #('Core' 'Code').
		
		spec group: 'default' with: #('Base' 'GIO' 'Tests' 'Morphic' 'MorphicTests').
		
		spec group: 'PangoStandalone' with: #('Pango' 'PangoStandaloneEngine').

]

{ #category : 'doits' }
BaselineOfGtk >> installGtkDriver [
			
	"Do not switch driver if we are not in MacOS (mac requires to run a 
	 single event loop)"
	Smalltalk platform isMacOS ifFalse: [ ^ self ]. 
			
	"If we installed OSGtkDriver, we want to use it as default"
	Smalltalk globals
		at: #OSGtkDriver
		ifPresent: [ :driverClass | OSWindowDriver driverClass: driverClass ]
]

{ #category : 'doits' }
BaselineOfGtk >> installRunner [

	self class environment  
		at: #gMainThreadRunner
		put: ((self class environment at: #GMainThreadRunner) uniqueInstance)
]

{ #category : 'baseline' }
BaselineOfGtk >> lightLogger: spec [

	spec baseline: 'LightLogger' with: [ 
		spec 
			repository: 'github://pharo-project/pharo-beacon';
			loads: #('default') ]
]

{ #category : 'doits' }
BaselineOfGtk >> postLoad [

	self installRunner.
	self installGtkDriver.
	self recompileStructures.
	(Smalltalk classNamed: #GEnumeration) allSubclassesDo: [ :each | each initializeEnumeration ].
	(Smalltalk classNamed: #GStructure) allSubclassesDo: [ :each | each compiledSpec ].
]

{ #category : 'doits' }
BaselineOfGtk >> recompileStructures [
	"Recompile structures (just to be sure we match everything we need"

	(Smalltalk classNamed: #GtkWidget) ifNotNil: [ :c | c withAllSubclassesDo: #recompile ]
]
