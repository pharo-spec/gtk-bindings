"
GtkWidget — Base class for all widgets.

https://docs.gtk.org/gtk4/class.Widget.html 


"
Class {
	#name : 'GtkWidget',
	#superclass : 'GObject',
	#traits : 'GtkTLibrary',
	#classTraits : 'GtkTLibrary classTrait',
	#instVars : [
		'data',
		'deferActions',
		'eventControllers',
		'actionGroups'
	],
	#pools : [
		'GtkAccelFlags',
		'GtkAlign',
		'GtkOrientation',
		'GtkStateFlags'
	],
	#category : 'Gtk-Widget',
	#package : 'Gtk',
	#tag : 'Widget'
}

{ #category : 'accessing' }
GtkWidget class >> bindingSet [
	"Binding set gives access to the bindings of a class.
	 It is possible to use it to override the default keybindings defined.
	 For example, this is how you map a context menu popup to <meta+t>:

	 GtkTextView bindingSet
	 	addSignal: $t asciiValue
	 	modifiers: GdkModifierType GDK_META_MASK
	 	signal: 'popup-menu'.
	"

	self deprecated: #Gtk4
]

{ #category : 'library path' }
GtkWidget class >> ffiLibraryName [
	^ GtkLibrary
]

{ #category : 'instance creation' }
GtkWidget class >> fromHandle: handle [
	^ (self basicNew setHandle: handle) initialize
]

{ #category : 'accessing' }
GtkWidget class >> gClassSize [
	"hardcoded. I took the size by executing sizeof in a C program"

	^ 824
]

{ #category : 'accessing' }
GtkWidget class >> gSize [

	^ 32
]

{ #category : 'accessing' }
GtkWidget class >> gType [ 
	"This method was automatically generated"

	^ self ffiCall: #(gsize gtk_widget_get_type())
]

{ #category : 'private' }
GtkWidget class >> gtkBindingSetByClass: object_class [

	self deprecated: #Gtk4
]

{ #category : 'instance creation' }
GtkWidget class >> newFrom: aSimilarObject [

	^ self fromHandleUnowned: aSimilarObject getHandle
]

{ #category : 'private' }
GtkWidget class >> widgetDestroy: widget [

	self deprecated: #Gtk4
]

{ #category : 'accessing - actions' }
GtkWidget >> actionGroups [
	"Answer the action groups installed on me.

	 Drop entries whose native group was released or invalidated across an image
	 save/restore. Keeping a dead entry makes later #insertActionGroup:actions:
	 reuse it, and g_action_map_add_action crashes on a null action map."

	actionGroups ifNil: [ ^ SmallDictionary new ].
	actionGroups keys asArray do: [ :each |
		(actionGroups at: each) isValidHandle ifFalse: [
			actionGroups removeKey: each ] ].
	^ actionGroups
]

{ #category : 'accessing - actions' }
GtkWidget >> activateAction: name [ 

	^ self 
		activateAction: name 
		arguments: GVariant null
]

{ #category : 'accessing - actions' }
GtkWidget >> activateAction: name arguments: args [ 

	^ self ffiCall: #(gboolean gtk_widget_activate_action_variant (
	self,
	const char* name,
	GVariant* args))
]

{ #category : 'accessing' }
GtkWidget >> addAccelerator: aString group: anAccelGroup shortcut: aShortcut [

	self deprecated: #Gtk4
]

{ #category : 'accessing - events' }
GtkWidget >> addButtonPressEvent: aBlock [
	"adds a button press event.
	 aBlock does not receives an event as argument"
	
	self addPrimaryButtonPressEvent: aBlock.
	self addMiddleButtonPressEvent: aBlock.
	self addSecondaryButtonPressEvent: aBlock
]

{ #category : 'accessing - events' }
GtkWidget >> addButtonReleaseEvent: aBlock [
	"adds a button release event.
	 aBlock does not receives an event as argument"

	self addPrimaryButtonReleaseEvent: aBlock.
	self addMiddleButtonReleaseEvent: aBlock.
	self addSecondaryButtonReleaseEvent: aBlock
]

{ #category : 'style' }
GtkWidget >> addClass: css_class [

	self ffiCall: #(void gtk_widget_add_css_class (self, const char* css_class))
]

{ #category : 'accessing - events' }
GtkWidget >> addClickEvent: aBlock [
	"adds a click event.
	 aBlock does not receives arguments"

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'click';
			beButtonPrimary;
			connectPressed: aBlock ]
]

{ #category : 'private - events' }
GtkWidget >> addController: controller [

	eventControllers ifNil: [ eventControllers := #() ].
	eventControllers := eventControllers copyWith: controller.
		
	self basicAddController: controller.
	
	"the widget will take control (see https://docs.gtk.org/gtk4/method.Widget.add_controller.html)"
	controller doNotAutoRelease.
	
	^ controller
]

{ #category : 'accessing - events' }
GtkWidget >> addDoubleClickEvent: aBlock [
	"adds a doible click event.
	 aBlock does not receives arguments."

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'click';
			beButtonPrimary;
			connectPressed: [ :event | 
				event numberPress = 2 
					ifTrue: [ aBlock cull: event ] ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addEnterEvent: aBlock [
	"adds a mouse enter event.
	 aBlock receives a `GdkSimulatedCrossingEnterEvent` as argument"

	self addEventControllerMotionWith: [ :aController |
		aController connectEnter: aBlock ]
]

{ #category : 'private - events' }
GtkWidget >> addEventControllerFocusWith: aBlock [

	"focus controllers stack (I can stack focus enter and focus leave)"
	aBlock value: (self
		detectController: [ :each | each isFocusController ]
		ifNone: [ self addController: GtkEventControllerFocus new ])
]

{ #category : 'private - events' }
GtkWidget >> addEventControllerMotionWith: aBlock [

	"key event controllers stack (I can stack key pressed and key released events)"
	aBlock value: (self
		detectController: [ :each | each isMotionController ]
		ifNone: [ self addController: GtkEventControllerMotion new ])
]

{ #category : 'private - events' }
GtkWidget >> addEventControllerScrollWith: aBlock [
	| gesture |

	"scroll event controllers do not stack"
	gesture := GtkEventControllerScroll new.
	aBlock value: gesture.
	self addController: gesture
]

{ #category : 'accessing' }
GtkWidget >> addEvents: events [
	
	self deprecated: #Gtk4
]

{ #category : 'accessing - events' }
GtkWidget >> addFocusEnterEvent: aBlock [
	"adds a focus enter event.
	 aBlock receives zero arguments"

	self addEventControllerFocusWith: [ :aController |
		aController connectEnter: aBlock ]
]

{ #category : 'accessing - events' }
GtkWidget >> addFocusLeaveEvent: aBlock [
	"adds a focus leave event.
	 aBlock receives zero arguments"

	self addEventControllerFocusWith: [ :aController |
		aController connectLeave: aBlock ]
]

{ #category : 'private - events' }
GtkWidget >> addGestureClickWith: aBlock [
	| gesture |

	"click gestures do not stack (they can be any kind, any button, etc.)"
	gesture := GtkGestureClick new.
	aBlock value: gesture.
	self addController: gesture
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> addGlobalShortcut: aShortcut [

	self addGlobalShortcutControllerWith: [ :aController |
		aController addShortcut: aShortcut ]
]

{ #category : 'private - events' }
GtkWidget >> addGlobalShortcutControllerWith: aBlock [

	"shortcut controllers stack (but just if same level)"
	aBlock value: (self
		detectController: [ :each | each isShortcutController and: [ each isGlobal ] ]
		ifNone: [ 
			self addController: (GtkShortcutController new 
				beGlobal; 
				yourself) ])
]

{ #category : 'accessing - events' }
GtkWidget >> addHorizontalScrollEvent: aBlock [
	"connects to scroll signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self addEventControllerScrollWith: [ :controller |
		controller 
			beHorizontal;
			connectScroll: aBlock ]
]

{ #category : 'private - events' }
GtkWidget >> addKeyEventControllerWith: aBlock [

	"key event controllers stack (I can stack key pressed and key released events)"
	aBlock value: (self 
		detectController: [ :each | each isKeyController ]  
		ifNone: [ self addController: GtkEventControllerKey new ])
]

{ #category : 'accessing - events' }
GtkWidget >> addKeyModifiersEvent: aBlock [
	"aBlock receives a `GdkModifierType`"

	self addKeyEventControllerWith: [ :keyController |
		keyController
			name: 'key-controller';
			connectModifiers: aBlock ]
]

{ #category : 'accessing - events' }
GtkWidget >> addKeyPressEvent: aBlock [
	"aBlock receives a `GdkSimulatedKeyEvent`"

	self addKeyEventControllerWith: [ :keyController |
		keyController
			name: 'key-controller';
			connectKeyPressed: aBlock ]
]

{ #category : 'accessing - events' }
GtkWidget >> addKeyReleaseEvent: aBlock [
	"aBlock receives a `GdkSimulatedKeyEvent`"

	self addKeyEventControllerWith: [ :keyController |
		keyController
			name: 'key-controller';
			connectKeyReleased: aBlock ]
]

{ #category : 'accessing - events' }
GtkWidget >> addLeaveEvent: aBlock [
	"adds a mouse leave event.
	 aBlock receives a `GdkSimulatedCrossingLeaveEvent` as argument"

	self addEventControllerMotionWith: [ :aController |
		aController connectLeave: aBlock ]
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> addManagedShortcut: aShortcut [

	self addManagedShortcutControllerWith: [ :aController |
		aController addShortcut: aShortcut ]
]

{ #category : 'private - events' }
GtkWidget >> addManagedShortcutControllerWith: aBlock [

	"shortcut controllers stack (but just if same level)"
	aBlock value: (self
		detectController: [ :each | each isShortcutController and: [ each isManaged ] ]
		ifNone: [ 
			self addController: (GtkShortcutController new 
				beManaged; 
				yourself) ])
]

{ #category : 'accessing - events' }
GtkWidget >> addMiddleButtonPressEvent: aBlock [
	"adds a button press event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture name: 'press-middle';
			beButtonPrimary;
			connectPressed: [ :anEvent | aBlock value: anEvent beMiddleButton ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addMiddleButtonReleaseEvent: aBlock [
	"adds a button release event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'release-middle';
			beButtonMiddle;
			connectReleased: [ :anEvent | aBlock value: anEvent beMiddleButton ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addMotionEvent: aBlock [
	"adds a mouse motion (move) event.
	 aBlock receives a `GdkSimulatedMotionEvent` as argument"

	self addEventControllerMotionWith: [ :aController |
		aController connectMotion: aBlock ]
]

{ #category : 'accessing - tick' }
GtkWidget >> addOneShotTickCallback: aBlock [
	| callback id |
	
	callback := GCallback 
		signature: #(gboolean (void* selfHandle, "GdkFrameClock*"void *frame_clock, gpointer user_data)) 
		block: [ :selfHandle :frame_clock :user_data | 
			aBlock cull: self.
			self removeTickCallback: id.
			callbacks remove: callback.
			false "do not reuse"].
			
	self registerCallback: callback.
	id := self addTickCallback: callback
]

{ #category : 'accessing - events' }
GtkWidget >> addPrimaryButtonPressEvent: aBlock [
	"adds a button press event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture name: 'press-primary';
			beButtonPrimary;
			connectPressed: [ :anEvent | aBlock value: anEvent bePrimaryButton ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addPrimaryButtonReleaseEvent: aBlock [
	"adds a button release event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'release-primary';
			beButtonPrimary;
			connectReleased: [ :anEvent | aBlock value: anEvent bePrimaryButton ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addRightClickEvent: aBlock [
	"adds a click event.
	 aBlock does receives an event argument"

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'right-click';
			beButtonSecondary;
			connectPressed: aBlock ]
]

{ #category : 'accessing - events' }
GtkWidget >> addSecondaryButtonPressEvent: aBlock [
	"adds a button press event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture name: 'press-secondary';
			beButtonPrimary;
			connectPressed: [ :anEvent | aBlock value: anEvent beSecondaryButton ] ]
]

{ #category : 'accessing - events' }
GtkWidget >> addSecondaryButtonReleaseEvent: aBlock [
	"adds a button release event.
	 aBlock does not receives an event as argument"

	self addGestureClickWith: [ :gesture |
		gesture
			name: 'release-secondary';
			beButtonSecondary;
			connectReleased: [ :anEvent | aBlock value: anEvent beSecondaryButton ] ]
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> addShortcut: aShortcut [

	self addShortcutControllerWith: [ :aController |
		aController addShortcut: aShortcut ]
]

{ #category : 'private - events' }
GtkWidget >> addShortcutControllerWith: aBlock [

	"shortcut controllers stack"
	aBlock value: (self
		detectController: [ :each | each isShortcutController and: [ each isLocal ] ]
		ifNone: [ 
			self addController: (GtkShortcutController new
				beLocal;
				yourself) ])
]

{ #category : 'accessing - tick' }
GtkWidget >> addTickCallback: aCallback [

	self ffiCall: #(guint gtk_widget_add_tick_callback (
		self, 
		"GtkTickCallback"GCallback aCallback, 
		"gpointer user_data" NULL,
  		"GDestroyNotify notify" NULL))
]

{ #category : 'accessing - events' }
GtkWidget >> addVerticalScrollEvent: aBlock [
	"connects to scroll signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self addEventControllerScrollWith: [ :controller |
		controller 
			beVertical;
			connectScroll: aBlock ]
]

{ #category : 'accessing - children' }
GtkWidget >> allConcreteWidgetChildren [
	"answer this widget with all its children, trying to map them to its concrete type"

	^ self widgetChildren 
		inject: #() 
		into: [ :all :each | all, each withAllConcreteWidgetChildren ]
]

{ #category : 'accessing - children' }
GtkWidget >> allWidgetChildren [
	"answer this widget with all its children"
	
	^ self widgetChildren 
		inject: #()
		into: [ :all :each | all, each withAllWidgetChildren ]
]

{ #category : 'accessing' }
GtkWidget >> allocation [
	| allocation |
	
	allocation := GtkAllocation new.
	self getAllocation: allocation.
	^ allocation asRectangle
]

{ #category : 'accessing - children' }
GtkWidget >> ancesorOfClass: aWidgetClass [
	| ancestorHandle |

	ancestorHandle := self ancesorOfGType: aWidgetClass gType.
	^ ancestorHandle isNull
		ifTrue: [ nil ]
		ifFalse: [ aWidgetClass fromHandleUnowned: handle ]
]

{ #category : 'private' }
GtkWidget >> ancesorOfGType: widget_type [

	^ self ffiCall: #(void* gtk_widget_get_ancestor (self, "GType"gsize widget_type))
]

{ #category : 'converting' }
GtkWidget >> asListBoxRow [

	^ GtkListBoxRow newWidget: self
]

{ #category : 'initialization' }
GtkWidget >> autoObjectUnref [
	"do not unref widgets because freeing the window that contains them will do it already.
	 there are however some cases where one may need to take control, in which case one may 
	 override this method and restore its function (see overrides as examples)"
]

{ #category : 'external resource management' }
GtkWidget >> autoRelease [

	GRegisterAutoReleaseAnnouncement emitWidget: self.
	^ super autoRelease
]

{ #category : 'private - events' }
GtkWidget >> basicAddController: controller [

	self ffiCall: #(void gtk_widget_add_controller (self, GtkEventController* controller))
]

{ #category : 'private' }
GtkWidget >> basicGrabDefault [

	self deprecated: #Gtk4
]

{ #category : 'private' }
GtkWidget >> basicInsertActionGroup: name actions: group [

	self ffiCall: #(void gtk_widget_insert_action_group (
		self, 
		char* name, 
		"GActionGroup*"GObject *group))
]

{ #category : 'private' }
GtkWidget >> basicRemoveActionGroup: name [

	self ffiCall: #(void gtk_widget_insert_action_group (
		self, 
		char* name, 
		"GActionGroup*"NULL))
]

{ #category : 'private - events' }
GtkWidget >> basicRemoveController: controller [

	self ffiCall: #(void gtk_widget_remove_controller (self, GtkEventController* controller))
]

{ #category : 'accessing' }
GtkWidget >> beNotVisible [

	self visible: false
]

{ #category : 'accessing' }
GtkWidget >> beVisible [

	self visible: true
]

{ #category : 'drawing' }
GtkWidget >> boundingBox [
	| positionInTopLevel |

	positionInTopLevel := self positionInTopLevel.
	^ positionInTopLevel corner: positionInTopLevel + self size
]

{ #category : 'private' }
GtkWidget >> canDefault: can_default [

	self deprecated: #Gtk4 "this is set in the window now"
]

{ #category : 'accessing - focus' }
GtkWidget >> canFocus [

	^ self ffiCall: #(gboolean gtk_widget_get_can_focus (self))
]

{ #category : 'accessing - focus' }
GtkWidget >> canFocus: can_focus [

	^ self ffiCall: #(void gtk_widget_set_can_focus (self, gboolean can_focus))
]

{ #category : 'private' }
GtkWidget >> cleanupAfterReplacing [
]

{ #category : 'accessing' }
GtkWidget >> clipboard [

	^ self ffiCall: #(GdkClipboard *gtk_widget_get_clipboard (self))
]

{ #category : 'accessing' }
GtkWidget >> color [

	^ self colorRGBA asColor
]

{ #category : 'accessing' }
GtkWidget >> colorRGBA [
	| colorRGBA |
	
	colorRGBA := GdkRGBA new.
	self getColorRGBAInto: colorRGBA.
	^ colorRGBA
]

{ #category : 'signaling' }
GtkWidget >> connectButtonPressEvent: aBlock [
	"connects to button-press-event signal 
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: 'Use a gesture now'
]

{ #category : 'signaling' }
GtkWidget >> connectButtonReleaseEvent: aBlock [
	"connects to button-release-event signal 
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: 'Use a gesture now'
]

{ #category : 'signaling' }
GtkWidget >> connectClicked: aBlock [

	self deprecated: 'Use a gesture now'
]

{ #category : 'signaling' }
GtkWidget >> connectDeleteEvent: aBlock [
	"answers whether the widget can be deleted ot not"
	
	self deprecated: #Gtk
]

{ #category : 'signaling' }
GtkWidget >> connectDestroy: aBlock [

	(GDestroyCallback do: [ :widget :aData | aBlock value ]) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectDoubleClicked: aBlock [
	
	self deprecated: 'Use a gesture now'
]

{ #category : 'signaling' }
GtkWidget >> connectDragBegin: aBlock [

	(GDragBeginCallback do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectDragEnd: aBlock [

	(GDragEndCallback do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectEnterNotify: aBlock [
	"connects to motion_notify_event signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectEvent: aBlock [

	(GEventCallback do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectEventAfter: aBlock [

	(GEventAfterCallback do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectFocusInEvent: aBlock [
	"we use a controller now"
	
	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectFocusOutEvent: aBlock [
	"we use a controller now"

	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectHide: aBlock [

	(GHideCallback do: [ :widget :user_data | aBlock value ]) connectTo: self 
]

{ #category : 'signaling' }
GtkWidget >> connectKeyPressEvent: aBlock [
 
	self deprecated: 'Gtk4: use a GtkEventControllerKey'
]

{ #category : 'signaling' }
GtkWidget >> connectKeyReleaseEvent: aBlock [

	self deprecated: 'Gtk4: use a GtkEventControllerKey'
]

{ #category : 'signaling' }
GtkWidget >> connectLeaveNotify: aBlock [
	"connects to motion_notify_event signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectMotionNotify: aBlock [
	"connects to motion_notify_event signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectNotifyProperty: property do: aBlock [

	(GNotifyPropertyCallback property: property do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectParentChanged: aBlock [ 

	self 
		connect: 'notify::parent' 
		signature: #(void (void *selfHandle, void *pspec, gpointer user_data)) 
		do: [ :selfHandle :pspec :user_data | 
			aBlock value ]
]

{ #category : 'signaling' }
GtkWidget >> connectRealize: aBlock [

	^ self 
		connect: 'realize' 
		do: aBlock
]

{ #category : 'signaling' }
GtkWidget >> connectRightClicked: aBlock [
	"connect to button-press-event signal but evaluates if this is 'secondary button', 
	 which is right click.
	 aBlock needs to answer a boolean to stop or not event propagation"
	
	(GSecondaryButtonPressEventCallback do: aBlock) connectTo: self
]

{ #category : 'signaling' }
GtkWidget >> connectScroll: aBlock [
	"connects to scroll_event signal.
	 aBlock needs to answer a boolean to stop or not event propagation"

	self deprecated: #Gtk4

]

{ #category : 'signaling' }
GtkWidget >> connectShow: aBlock [
	self connect: 'show' do: aBlock
]

{ #category : 'signaling' }
GtkWidget >> connectSizeAllocate: aBlock [

	self deprecated: #Gtk4
]

{ #category : 'signaling' }
GtkWidget >> connectUnmap: aBlock [

	self 
		connect: 'unmap' 
		do: aBlock
]

{ #category : 'signaling' }
GtkWidget >> connectWindowStateEvent: aBlock [

	self deprecated: #Gtk4
]

{ #category : 'accessing' }
GtkWidget >> contextMenu: aGtkMenu [
	"sets all needed to show a context menu. 
	 this is an extension to Gtk3, but it will make our lifes easier this side :).
	 It receives a valuable (usually a block)"

	self connectRightClicked: [ :event |
		aGtkMenu popupAtPointer: event.
		false ]
]

{ #category : 'accessing - fonts' }
GtkWidget >> createPangoLayout: text [

	^ self ffiCall: #(PangoLayout *gtk_widget_create_pango_layout ( self, const gchar* text ))
]

{ #category : 'accessing' }
GtkWidget >> cssClasses [
	| handle stringPointers |
	
	handle := self getCssClasses.
	stringPointers := handle 
		readArrayOf: FFIOop new 
		until: [ :each | each isNull ].
		
	^ [ 
		stringPointers collect: #utf8StringFromCString ]
	ensure: [
		stringPointers do: #free.
		handle free ]
]

{ #category : 'style' }
GtkWidget >> cssName [

	^ self ffiCall: #(const char* gtk_widget_get_css_name (self))
]

{ #category : 'accessing' }
GtkWidget >> data [
	"Stores any kind of 'data' you want to keep associated to the widget"

	^ data
]

{ #category : 'accessing' }
GtkWidget >> data: anObject [

	data := anObject
]

{ #category : 'private - deferring' }
GtkWidget >> deferAction: aBlock [
	"Deferred actions are needed because some settings (like #grabDefault) acquire sense once a 
	 widget is inserted into a window. Hence, we need to 'defer' this action until that moment. 
	 NOTE: For now, because I didn't find a better place, resolution of deferred actions are made 
	 when calling GtkWindow>>#showAll, maybe this needs to change in the future.". 

	deferActions ifNil: [ deferActions := #() ].
	deferActions := deferActions copyWith: aBlock
]

{ #category : 'initialization' }
GtkWidget >> delete [

	self isAlive ifFalse: [ ^ self ].
	self destroy
]

{ #category : 'accessing' }
GtkWidget >> destroy [
	
	self deprecated: #Gtk4
]

{ #category : 'private - events' }
GtkWidget >> detectController: detectBlock ifNone: noneBlock [

	eventControllers ifNil: [ ^ noneBlock value ].
	^ eventControllers 
		detect: detectBlock
		ifNone: noneBlock
]

{ #category : 'private - events' }
GtkWidget >> detectControllerKind: aClass ifNone: aBlock [

	^ self 
		detectController: [ :each | each class = aClass ]
		ifNone: aBlock
]

{ #category : 'private' }
GtkWidget >> display [

	^ self ffiCall: #(GdkDisplay *gtk_widget_get_display (self))
]

{ #category : 'private' }
GtkWidget >> dragDestSetFlags: flags targetsTypes: targets targetsAmount: n_targets actions: actions [

	self deprecated: #Gtk4
]

{ #category : 'private' }
GtkWidget >> dragDestUnset [

	self deprecated: #Gtk4
]

{ #category : 'accessing' }
GtkWidget >> events [
	
	self deprecated: #Gtk4
]

{ #category : 'accessing' }
GtkWidget >> events: events [
	
	self deprecated: #Gtk4
]

{ #category : 'private - deferring' }
GtkWidget >> executeDeferredActions [

	deferActions ifNil: [ ^ self ].
	deferActions do: [ :each | each value ].
	deferActions := nil
]

{ #category : 'geometry' }
GtkWidget >> expand: aBoolean [

	self hExpand: aBoolean.
	self vExpand: aBoolean
]

{ #category : 'library path' }
GtkWidget >> ffiLibraryName [
	^ self class ffiLibraryName
]

{ #category : 'accessing - parent' }
GtkWidget >> findParentSuchAs: aBlock [
	| concreteParent |

	concreteParent := self parent asConcreteType.
	^ (aBlock value: concreteParent)
		ifTrue: [ concreteParent ]
		ifFalse: [
			concreteParent isRoot 
				ifTrue: [ nil ]
				ifFalse: [ concreteParent findParentSuchAs: aBlock ] ]
]

{ #category : 'accessing - children' }
GtkWidget >> firstChild [

	^ self ffiCall: #(GtkWidget* gtk_widget_get_first_child (self))
]

{ #category : 'accessing - focus' }
GtkWidget >> focusOnClick: focus_on_click [

	self ffiCall: #(void gtk_widget_set_focus_on_click (
		self,
		gboolean focus_on_click))
]

{ #category : 'accessing - focus' }
GtkWidget >> focusable: focusable [

	self ffiCall: #(void gtk_widget_set_focusable (self, gboolean focusable))
]

{ #category : 'accessing - fonts' }
GtkWidget >> fontMap: font_map [

	^ self ffiCall: #(void gtk_widget_set_font_map (self, PangoFontMap *font_map))
]

{ #category : 'accessing' }
GtkWidget >> gdkWindow [

	self 
		deprecated: #Gtk4 
		transformWith: '`@receiver gdkWindow' -> '`@receiver gdkSurface'
]

{ #category : 'private' }
GtkWidget >> getAllocatedHeight [
	"Returns the height that has currently been allocated to widget . This function is intended to be used when implementing handlers for the “draw” function."

	^ self ffiCall: #(int gtk_widget_get_allocated_height(self))
]

{ #category : 'private' }
GtkWidget >> getAllocatedWidth [
	"Returns the width that has currently been allocated to widget . This function is intended to be used when implementing handlers for the “draw” function."

	^ self ffiCall: #(int gtk_widget_get_allocated_width(self))
]

{ #category : 'private' }
GtkWidget >> getAllocation: allocation [

	self ffiCall: #(void gtk_widget_get_allocation (self, GtkAllocation *allocation))
	
]

{ #category : 'private' }
GtkWidget >> getColorRGBAInto: color [

	^ self ffiCall: #(void gtk_widget_get_color (self, GdkRGBA* color))
]

{ #category : 'private' }
GtkWidget >> getCssClasses [

	self ffiCall: #("char**"void *gtk_widget_get_css_classes (self))
]

{ #category : 'private' }
GtkWidget >> getNative [
	"I will get the window from GtkApplication (to keep identity), so I answer just the 
	 ExternalAddress, skiping any other object creation."

	^ self ffiCall: #(void* gtk_widget_get_native (self))
]

{ #category : 'geometry' }
GtkWidget >> getPreferredHeightTo: dest_minimum_height naturalTo: dest_natural_height [

	self deprecated: #Gtk4
]

{ #category : 'geometry' }
GtkWidget >> getPreferredMinimalHeight [

	self deprecated: #Gtk4
]

{ #category : 'geometry' }
GtkWidget >> getPreferredMinimalWidth [

	self deprecated: #Gtk4
]

{ #category : 'geometry' }
GtkWidget >> getPreferredNaturalHeight [

	self deprecated: #Gtk4
]

{ #category : 'geometry' }
GtkWidget >> getPreferredNaturalWidth [

	self deprecated: #Gtk4
]

{ #category : 'geometry' }
GtkWidget >> getPreferredSizeMin: minimum_size natural: natural_size [

	self ffiCall: #(void gtk_widget_get_preferred_size (
		self, 
		GtkRequisition *minimum_size,
		GtkRequisition *natural_size))
]

{ #category : 'geometry' }
GtkWidget >> getPreferredWidthTo: dest_minimum_width naturalTo: dest_natural_width [

	self deprecated: #Gtk4
]

{ #category : 'private' }
GtkWidget >> getSize: orientation [

	^ self ffiCall: #(int gtk_widget_get_size (self, GtkOrientation orientation))
]

{ #category : 'private' }
GtkWidget >> getTopLevel [
	"I will get the window from GtkApplication (to keep identity), so I answer just the 
	 ExternalAddress, skiping any other object creation."

	self deprecated: #Gtk4
]

{ #category : 'private' }
GtkWidget >> getWindow [
	"Returns the height that has currently been allocated to widget . This function is intended to be used when implementing handlers for the “draw” function."

	self deprecated: #Gtk4
]

{ #category : 'accessing - focus' }
GtkWidget >> grabFocus [

	^ self ffiCall: #(gboolean gtk_widget_grab_focus (self))
]

{ #category : 'geometry' }
GtkWidget >> hAlign [
	^ self ffiCall: #(GtkAlign gtk_widget_get_halign (self))
]

{ #category : 'geometry' }
GtkWidget >> hAlign: align [
	^ self ffiCall: #(void gtk_widget_set_halign (self, GtkAlign align))
]

{ #category : 'geometry' }
GtkWidget >> hAlignCenter [

	self hAlign: GTK_ALIGN_CENTER
]

{ #category : 'geometry' }
GtkWidget >> hAlignEnd [

	self hAlign: GTK_ALIGN_END
]

{ #category : 'geometry' }
GtkWidget >> hAlignStart [

	self hAlign: GTK_ALIGN_START
]

{ #category : 'geometry' }
GtkWidget >> hExpand: expand [

	self ffiCall: #(void gtk_widget_set_hexpand (self, gboolean expand))
]

{ #category : 'testing' }
GtkWidget >> hasActionGroupNamed: aName [

	^ self actionGroups 
		at: aName 
		ifPresent: [ :ignore | true ]
		ifAbsent: [ false ]
]

{ #category : 'testing' }
GtkWidget >> hasCssClass: css_class [

	^ self ffiCall: #(gboolean gtk_widget_has_css_class (self, const char* css_class))
]

{ #category : 'testing' }
GtkWidget >> hasTooltip [

	self ffiCall: #(gboolean gtk_widget_get_has_tooltip (self))
]

{ #category : 'accessing' }
GtkWidget >> hasTooltip: has_tooltip [

	self ffiCall: #(void gtk_widget_set_has_tooltip (self, gboolean has_tooltip))
]

{ #category : 'geometry' }
GtkWidget >> height [

	^ self getSize: GTK_ORIENTATION_VERTICAL
]

{ #category : 'geometry' }
GtkWidget >> height: aNumber [

	self sizeRequest: self width @ aNumber
]

{ #category : 'showing' }
GtkWidget >> hide [
	
	self 
		deprecated: #Gtk4 
		transformWith: '`@received hide' -> '`@receiver beNotVisible'.
		
	self beNotVisible
]

{ #category : 'accessing - actions' }
GtkWidget >> insertActionGroup: aName actions: aGroup [

	aGroup hasActions ifFalse: [ 
		"do not insert empty groups"
		^ self ].

	actionGroups ifNil: [ actionGroups := SmallDictionary new ].
	(actionGroups includesKey: aName) ifTrue: [ 
		self error: 'There is already an action group named "', aName, '" in widget' ].
	actionGroups at: aName put: aGroup.
	self 
		basicInsertActionGroup: aName 
		actions: aGroup.	
	aGroup objectUnrefNow
]

{ #category : 'testing' }
GtkWidget >> isBin [

	^ false
]

{ #category : 'testing' }
GtkWidget >> isConfiguredVisible [
	^ self ffiCall: #(gboolean gtk_widget_get_visible (self))
]

{ #category : 'testing' }
GtkWidget >> isContainer [

	^ false
]

{ #category : 'testing' }
GtkWidget >> isFocus [
	^ self ffiCall: #(gboolean gtk_widget_is_focus (self))
]

{ #category : 'testing' }
GtkWidget >> isFocusOnClick [

	^ self ffiCall: #(gboolean gtk_widget_get_focus_on_click (self))
]

{ #category : 'testing' }
GtkWidget >> isFocusable [

	^ self ffiCall: #(gboolean gtk_widget_get_focusable (self))
]

{ #category : 'testing' }
GtkWidget >> isHExpand [

	self ffiCall: #(gboolean gtk_widget_get_hexpand (self))
]

{ #category : 'testing' }
GtkWidget >> isRoot [
	"this is just true in the case of GtkWindow, but I want to be able to ask like that"
	| root |

	root := self root.
	^ root isNullOrNil not 
		and: [ self getHandle = root getHandle ]
]

{ #category : 'testing' }
GtkWidget >> isSensitive [
	"Returns the widget’s effective sensitivity, which means it is sensitive itself and also its parent widget is sensitive"

	^ self ffiCall: #(gboolean gtk_widget_is_sensitive (self))
]

{ #category : 'testing' }
GtkWidget >> isVExpand [

	self ffiCall: #(gboolean gtk_widget_get_vexpand (self))
]

{ #category : 'testing' }
GtkWidget >> isVisible [

	^ self ffiCall: #(gboolean gtk_widget_is_visible (self))
]

{ #category : 'testing' }
GtkWidget >> isWindow [

	^ false
]

{ #category : 'accessing' }
GtkWidget >> layoutManager [

	^ self ffiCall: #(GtkLayoutManager* gtk_widget_get_layout_manager (self))
]

{ #category : 'accessing' }
GtkWidget >> layoutManager: layout_manager [

	self ffiCall: #(void gtk_widget_set_layout_manager (self, GtkLayoutManager* layout_manager))
]

{ #category : 'geometry' }
GtkWidget >> margin [

	self deprecated: 'Gtk4. Use margin* methods.'.

	^ 0
]

{ #category : 'geometry' }
GtkWidget >> margin: aMarginOrNumber [
	| margin |

	margin := aMarginOrNumber asMargin.
	self marginTop: margin top.	
	self marginStart: margin left.
	self marginBottom: margin bottom.	
	self marginEnd: margin right
]

{ #category : 'geometry' }
GtkWidget >> marginBottom [

	^ self ffiCall: #(gint gtk_widget_get_margin_bottom (self))
]

{ #category : 'geometry' }
GtkWidget >> marginBottom: margin [

	self ffiCall: #(void gtk_widget_set_margin_bottom (self, gint margin))
]

{ #category : 'geometry' }
GtkWidget >> marginEnd [

	^ self ffiCall: #(gint gtk_widget_get_margin_end (self))
]

{ #category : 'geometry' }
GtkWidget >> marginEnd: margin [

	self ffiCall: #(void gtk_widget_set_margin_end (self, gint margin))
]

{ #category : 'geometry' }
GtkWidget >> marginStart [

	^ self ffiCall: #(gint gtk_widget_get_margin_start (self))
]

{ #category : 'geometry' }
GtkWidget >> marginStart: margin [

	self ffiCall: #(void gtk_widget_set_margin_start (self, gint margin))
]

{ #category : 'geometry' }
GtkWidget >> marginTop [

	^ self ffiCall: #(gint gtk_widget_get_margin_top (self))
]

{ #category : 'geometry' }
GtkWidget >> marginTop: margin [

	self ffiCall: #(void gtk_widget_set_margin_top (self, gint margin))
]

{ #category : 'geometry' }
GtkWidget >> measure: orientation [

	^ (GtkWidgetMeasure
		newWidget: self
		orientation: orientation)
		measure
]

{ #category : 'geometry' }
GtkWidget >> measureHorizontal [

	^ self measure: GTK_ORIENTATION_HORIZONTAL
]

{ #category : 'geometry' }
GtkWidget >> measureVertical [

	^ self measure: GTK_ORIENTATION_VERTICAL
]

{ #category : 'accessing - children' }
GtkWidget >> nextSibling [

	^ self ffiCall: #(GtkWidget* gtk_widget_get_next_sibling (self))
]

{ #category : 'private - events' }
GtkWidget >> observeControllers [

	^ self ffiCall: #(GListModel* gtk_widget_observe_controllers (self))
]

{ #category : 'accessing - fonts' }
GtkWidget >> pangoContext [

	^ self ffiCall: #(PangoContext *gtk_widget_get_pango_context (self))
]

{ #category : 'accessing - parent' }
GtkWidget >> parent [

	^ self ffiCall: #(GtkWidget* gtk_widget_get_parent (self))
]

{ #category : 'accessing - parent' }
GtkWidget >> parent: parent [

	self ffiCall: #(void gtk_widget_set_parent (self, GtkWidget* parent))
]

{ #category : 'accessing - parent' }
GtkWidget >> parentWindow [ 
	| windowHandle |
	
	windowHandle := self getNative.
	windowHandle isNull ifTrue: [ ^ nil ].
	
	^ GtkEngine current windowByHandle: windowHandle
]

{ #category : 'accessing' }
GtkWidget >> path [

	self deprecated: #Gtk4
]

{ #category : 'drawing' }
GtkWidget >> positionInTopLevel [

	^ self
		translateCoordinates: 0@0
		to: self root
]

{ #category : 'geometry' }
GtkWidget >> preferredSizeMinimum [
	| min natural |
	
	min := GtkRequisition new.
	natural := GtkRequisition new.
	self 
		getPreferredSizeMin: min 
		natural: natural.
	
	^ min width @ min height
]

{ #category : 'geometry' }
GtkWidget >> preferredSizeNatural [
	| min natural |
	
	min := GtkRequisition new.
	natural := GtkRequisition new.
	self 
		getPreferredSizeMin: min 
		natural: natural.
	
	^ natural width @ natural height
]

{ #category : 'accessing' }
GtkWidget >> queueAllocate [

	^ self ffiCall: #(void gtk_widget_queue_allocate (self))
]

{ #category : 'accessing' }
GtkWidget >> queueDraw [

	^ GtkQueueDraw uniqueInstance queueDraw: self
]

{ #category : 'accessing' }
GtkWidget >> queueResize [

	^ self ffiCall: #(void gtk_widget_queue_resize (self))
]

{ #category : 'accessing' }
GtkWidget >> queueResizeNoRedraw [

	self deprecated: #Gtk4
]

{ #category : 'accessing - actions' }
GtkWidget >> removeActionGroupNamed: aName [
	| group |

	group := self actionGroups removeKey: aName ifAbsent: [ ^ self ].
	group removeAll.
	self basicRemoveActionGroup: aName
]

{ #category : 'accessing - actions' }
GtkWidget >> removeAllActions [

	actionGroups ifNil: [ ^ self ].
	actionGroups keysAndValuesDo: [ :aName :aGroup | 
		aGroup removeAll.
		self basicRemoveActionGroup: aName ].
	actionGroups removeAll
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> removeAllShortcuts [
	eventControllers ifNil: [ ^ self ].

	(eventControllers 
		select: [ :each | each isShortcutController ])
		do: [ :each | self removeController: each ]
]

{ #category : 'style' }
GtkWidget >> removeClass: css_class [

	self ffiCall: #(void gtk_widget_remove_css_class (self, const char* css_class))
]

{ #category : 'private - events' }
GtkWidget >> removeController: controller [

	eventControllers := eventControllers copyWithout: controller.
		
	self basicRemoveController: controller.
	
	^ controller
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> removeGlobalShortcut: aShortcut [

	self addGlobalShortcutControllerWith: [ :aController |
		aController removeShortcut: aShortcut ]
]

{ #category : 'accessing - shortcuts' }
GtkWidget >> removeShortcut: aShortcut [

	self addShortcutControllerWith: [ :aController |
		aController removeShortcut: aShortcut ]
]

{ #category : 'accessing - tick' }
GtkWidget >> removeTickCallback: anId [

	self ffiCall: #(void gtk_widget_remove_tick_callback (self, guint anId))
]

{ #category : 'accessing' }
GtkWidget >> root [

	^ self ffiCall: #("GtkRoot "GtkWindow *gtk_widget_get_root (self))
]

{ #category : 'geometry' }
GtkWidget >> scaleFactor [
	"See https://developer.gnome.org/gtk3/stable/GtkWidget.html#gtk-widget-get-scale-factor"

	^ self ffiCall: #(gint gtk_widget_get_scale_factor (self))
]

{ #category : 'accessing' }
GtkWidget >> sensitive [
	
	^ self ffiCall: #(gboolean gtk_widget_get_sensitive (self))
]

{ #category : 'accessing' }
GtkWidget >> sensitive: sensitive [
	"sensitive is the gtk equivallent of enable/disable"

	self ffiCall: #(void gtk_widget_set_sensitive (self, gboolean sensitive))
]

{ #category : 'accessing' }
GtkWidget >> setCursor: cursor [

	self ffiCall: #(void gtk_widget_set_cursor (self, GdkCursor* cursor))
]

{ #category : 'accessing' }
GtkWidget >> setCursorFromName: aName [

	self ffiCall: #(void gtk_widget_set_cursor_from_name (self, const char* aName))
]

{ #category : 'private' }
GtkWidget >> setTooltipText: text [

	^ self ffiCall: #(void gtk_widget_set_tooltip_text (self, const gchar *text))
]

{ #category : 'showing' }
GtkWidget >> show [

	self
		deprecated: #Gtk4
		transformWith: '`@receiver show' -> '`@receiver beVisible'.

	self beVisible
]

{ #category : 'showing' }
GtkWidget >> showAll [

	self deprecated: 'Removed in Gtk4'
]

{ #category : 'geometry' }
GtkWidget >> size [

	^  self width @ self height
]

{ #category : 'geometry' }
GtkWidget >> sizeAllocate: aRect [

	self widgetSizeAllocate: aRect asGtkAllocation
]

{ #category : 'geometry' }
GtkWidget >> sizeRequest: aPoint [

	self 
		sizeRequestWidth: aPoint x asInteger 
		height: aPoint y asInteger
]

{ #category : 'private' }
GtkWidget >> sizeRequestWidth: width height: height [

	^ self ffiCall: #(void gtk_widget_set_size_request(self, gint width, gint height ))
]

{ #category : 'style' }
GtkWidget >> styleContext [
	
	self deprecated: #Gtk4.
	^ self ffiCall: #(GtkStyleContext *gtk_widget_get_style_context (self))
]

{ #category : 'accessing' }
GtkWidget >> surface [

	^ self ffiCall: #(GdkSurface *gtk_native_get_surface (self))
]

{ #category : 'accessing' }
GtkWidget >> tooltipText [
	
	^ self ffiCall: #(String gtk_widget_get_tooltip_text (self))
]

{ #category : 'accessing' }
GtkWidget >> tooltipText: aString [

	self setTooltipText: aString
]

{ #category : 'accessing' }
GtkWidget >> translateCoordinates: aPoint to: aWidget [
	| result xBuffer yBuffer |

	xBuffer := FFIFloat64 newBuffer.
	yBuffer := FFIFloat64 newBuffer.

	result := self
		translateCoordinatesTo: aWidget
		x: aPoint x asFloat
		y: aPoint y asFloat
		toX: xBuffer
		toY: yBuffer.

	^ result
		ifTrue: [ (xBuffer doubleAt: 1) @ (yBuffer doubleAt: 1) ]
		ifFalse: [ aPoint ]
]

{ #category : 'accessing' }
GtkWidget >> translateCoordinatesTo: dest_widget x: src_x y: src_y toX: dest_x toY: dest_y [

	^ self ffiCall: #(gboolean gtk_widget_translate_coordinates (
		self,
		GtkWidget *dest_widget,
		gdouble src_x,
		gdouble src_y,
 		void *dest_x,
 		void *dest_y))
]

{ #category : 'accessing - parent' }
GtkWidget >> unparent [

	^ self ffiCall: #(void gtk_widget_unparent (self))
]

{ #category : 'geometry' }
GtkWidget >> vAlign [
	^ self ffiCall: #(GtkAlign gtk_widget_get_valign (self))
]

{ #category : 'geometry' }
GtkWidget >> vAlign: align [
	^ self ffiCall: #(void gtk_widget_set_valign (self, GtkAlign align))
]

{ #category : 'geometry' }
GtkWidget >> vAlignCenter [

	self vAlign: GTK_ALIGN_CENTER
]

{ #category : 'geometry' }
GtkWidget >> vAlignEnd [

	self vAlign: GTK_ALIGN_END
]

{ #category : 'geometry' }
GtkWidget >> vAlignStart [

	self vAlign: GTK_ALIGN_START
]

{ #category : 'geometry' }
GtkWidget >> vExpand: expand [

	self ffiCall: #(void gtk_widget_set_vexpand (self, gboolean expand))
]

{ #category : 'accessing' }
GtkWidget >> visible: visible [

	self ffiCall: #(void gtk_widget_set_visible (self, gboolean visible))
]

{ #category : 'private' }
GtkWidget >> widgetAddAccelerator: accel_signal group: accel_group key: accel_key modifiers: accel_mods accelFlags: accel_flags [

	self deprecated: #Gtk4
]

{ #category : 'accessing - children' }
GtkWidget >> widgetChildren [

	^ Array streamContents: [ :stream | 
		self widgetChildrenDo: [ :aWidget | stream nextPut: aWidget ] ]
]

{ #category : 'accessing - children' }
GtkWidget >> widgetChildrenDo: aBlock [
	| child |
	
	child := self firstChild.
	[ child getHandle isNull ] 
	whileFalse: [
		aBlock value: child.
		child := child nextSibling ]
]

{ #category : 'private' }
GtkWidget >> widgetPathLength: path_length path: path reversed: path_reversed [

	self deprecated: #Gtk4
]

{ #category : 'private' }
GtkWidget >> widgetSizeAllocate: allocation [

	self ffiCall: #(void gtk_widget_size_allocate (self, GtkAllocation *allocation))
	
]

{ #category : 'geometry' }
GtkWidget >> width [

	^ self getSize: GTK_ORIENTATION_HORIZONTAL
]

{ #category : 'geometry' }
GtkWidget >> width: aNumber [

	self sizeRequest: aNumber @ self height
]

{ #category : 'private' }
GtkWidget >> withAllChildrenDo: aBlock [

	aBlock cull: self
]

{ #category : 'accessing - parent' }
GtkWidget >> withAllConcreteParents [

	self isRoot ifFalse: [ 
		self parent isNullOrNil
			ifFalse: [ ^ self parent withAllConcreteParents, { self asConcreteType } ] ].
		
	^ { self asConcreteType }
]

{ #category : 'accessing - children' }
GtkWidget >> withAllConcreteWidgetChildren [
	"answer this widget with all its children, trying to map them to its concrete type"

	^ self widgetChildren 
		inject: { self asConcreteType } 
		into: [ :all :each | all, each withAllConcreteWidgetChildren ]
]

{ #category : 'accessing - parent' }
GtkWidget >> withAllParents [
	self isRoot ifFalse: [ 
		self parent isNullOrNil
			ifFalse: [ ^ self parent withAllParents, { self } ] ].
		
	^ { self }
]

{ #category : 'accessing - children' }
GtkWidget >> withAllWidgetChildren [
	"answer this widget with all its children"
	
	^ self widgetChildren 
		inject: { self } 
		into: [ :all :each | all, each withAllWidgetChildren ]
]
