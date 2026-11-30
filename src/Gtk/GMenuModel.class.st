"
https://docs.gtk.org/gio/class.MenuModel.html
"
Class {
	#name : 'GMenuModel',
	#superclass : 'GObject',
	#traits : 'GLibIOTLibrary',
	#classTraits : 'GLibIOTLibrary classTrait',
	#category : 'Gtk-Widget-Menu',
	#package : 'Gtk',
	#tag : 'Widget-Menu'
}

{ #category : 'accessing' }
GMenuModel >> actionAt: anIndex [

	| value |
	value := self itemAttributeValueAt: anIndex name: 'action'.
	^ value ifNil: [ nil ] ifNotNil: [ :variant | variant getString ]
]

{ #category : 'accessing' }
GMenuModel >> itemAttributeValueAt: anIndex name: aName [

	^ self ffiCall: #(GVariant* g_menu_model_get_item_attribute_value (
		self,
		gint anIndex,
		const gchar* aName,
		"GVariantType* expectedType"NULL))
]

{ #category : 'accessing' }
GMenuModel >> itemLinkAt: anIndex link: aLinkName [

	^ self ffiCall: #(GMenuModel* g_menu_model_get_item_link (
		self,
		gint anIndex,
		const gchar* aLinkName))
]

{ #category : 'testing' }
GMenuModel >> numberOfItems [

	^ self ffiCall: #(gint g_menu_model_get_n_items (self))
]

{ #category : 'accessing' }
GMenuModel >> sectionAt: anIndex [

	^ self itemLinkAt: anIndex link: 'section'
]

{ #category : 'accessing' }
GMenuModel >> submenuAt: anIndex [

	^ self itemLinkAt: anIndex link: 'submenu'
]
