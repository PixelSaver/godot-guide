# Godot UI Guide

## Preface
This guide will assume that you understand the Godot game engine to a basic degree; project settings, scenes, nodes, and scripts, and that you are working in Godot 4.8. There may be optional extra's for those who want to take it one step beyond the basics, but don't feel pressured to do all of this. Read through, do what feels right for you and your project, and branch off when you feel you understand.

> [!NOTE] CSS
> For those of you with CSS experience, a lot of nodes will look similar. I do not have this experience, but feel free to apply your knowledge here!

As one last note, I will reference the [Godot Documentation](https://docs.godotengine.org/en/stable/) a lot here, simply because it already has a lot of these resources. My goal is to 1) walk you through the right documentation and 2) hopefully provide something that the documentation doesn't have. 

Once you finish the guide, I hope all the links to documentation allow you to *explore it*; that's where you learn new things Godot can do (try searching things up before spending 5 hours reinventing the wheel; trust me, godot has so much more than you think)
## Outline
1. Control Nodes (UI Nodes)
	1. Window Settings
	2. Responsive Control
2. Containers
	1. Pixel margins vs responsive design
3. Example Scene
4. Theming
	1. Fonts
	2. Assets
	3. StyleBox
5. Interactiveness
	1. Hover
	2. Focus

## [Control Nodes](https://docs.godotengine.org/en/stable/classes/class_control.html)
For the sake of understanding, whenever I say `Control Node` you can imagine I'm saying `User Interface (UI) Node`. 

A bunch of different control nodes can be seen in [this link](https://docs.godotengine.org/en/stable/tutorials/ui/control_node_gallery.html) which is mainly the following image:![](attatchments/Pasted%20image%2020261223175216.png)

Mostly, these control nodes are one of two things:
1. Content Nodes - They do things ([Buttons](https://docs.godotengine.org/en/stable/classes/class_button.html#class-button), [Labels](https://docs.godotengine.org/en/stable/classes/class_label.html#class-label),  [LineEdits](https://docs.godotengine.org/en/stable/classes/class_lineedit.html#class-lineedit), and [TextEdits](https://docs.godotengine.org/en/stable/classes/class_textedit.html#class-textedit))
2. Layout Nodes - They order other nodes ([BoxContainers](https://docs.godotengine.org/en/stable/classes/class_boxcontainer.html#class-boxcontainer), [MarginContainers](https://docs.godotengine.org/en/stable/classes/class_margincontainer.html#class-margincontainer), [ScrollContainers](https://docs.godotengine.org/en/stable/classes/class_scrollcontainer.html#class-scrollcontainer), [TabContainers](https://docs.godotengine.org/en/stable/classes/class_tabcontainer.html#class-tabcontainer), [Popups](https://docs.godotengine.org/en/stable/classes/class_popup.html#class-popup))

But before we go into using them, let's make sure your window acts like it should.
### Window Settings
Changing window settings is important so that the player's view looks how you want it regardless of their screen size or ratio.

> [!NOTE] TL;DR
> If you want to skip through the settings section, at least change your stretch mode to canvas_items

The easiest way to set your viewport size and scaling would be to read through this [godot documentation page](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html), but I can make a general version for you, dear reader.

1. In **Project > Project Settings > Display > Window > Size** you can change the game's rendered viewport size. This is the base size of the window given no other inputs
   ![](attatchments/Pasted%20image%2020261223175852.png)
   ![](attatchments/Pasted%20image%2020261223175922.png)
   ![](attatchments/Pasted%20image%2020261223182003.png)
2. In **Project > Project Settings > Display > Window > (scroll down) Stretch > Mode** you can change how the game reacts to different scales. I recommend you set this to canvas_items if you're not doing pixel art.
3. In **Project > Project Settings > Display > Window > (scroll down) Stretch > Aspect** changes how the game reacts to different screen ratios. I recommend you set this to expand if you're not doing pixel art.![](attatchments/aspect_and_stretch_settings.gif)
### Sizing and Anchors
#### Anchors
Again, because everybody has different screen resolutions and ratios, and you don't want to run into the infamous `but it works on my pc` issue, we have to have controls be responsive.

The [Godot Documentation page](https://docs.godotengine.org/en/stable/tutorials/ui/size_and_anchors.html) wants you to use *anchor offsets*, but I'm going to tell you to use the anchors themselves. 

> [!NOTE] Why not anchor offsets?
> Not relevant if you're just here to learn UI, but I prefer anchors because they work relative to the screen; not to pixels. After working with Godot UI for so long, anything with offsets and pixels is usually a no from me, to keep the UI looking the same at different resolutions.

Let's use a Button node as an example (because we can see it easily). Say we want to make it cover the left half of the screen. Using anchors only (because there's a better way to do this with containers, as we'll learn in a bit), we can do this easily.
![](attatchments/05_button_anchor.gif)

The only issue with using *anchor points* is that first we need to set the **Anchor Preset** to **Full Rect**, and then **Custom**, otherwise the anchor's don't update (for some reason). This way though, you can use ratios and percentages in your UI very easily.

> [!NODE] Reminder
> I mentioned it just now, but *PLEASE SET IT TO FULL RECT* before doing anything with anchor points. I do this by muscle memory after doing this for hours... If you're using containers, ignore this. 

#### Miscellaneous Position and Offset Transform Notes
This is a section preparing you for coding changes to your UI (ex: changing size on mouse hover, changing color on mouse click, changing position on animation start)

The control's origin is at the top left. Thus, if you were to set a node's position to be the center, like I did with this TextureRect, you would notice it hanging lower and more to the right than expected.
![](attatchments/01_fake_middle_texturerect.gif)

To fix this, you *could* halve the control's size and offset the position by that amount... 

OR, you could take the easy way out and use offset_transform (my beloved). Essentially, offset_transform is like a second layer of transform (position, rotation, scale) on top of the calculated positions from the control node system. These are useful because the original node's position and sizing is actually calculated during runtime.


> [!NOTE] Offset Transform
> To use offset_transform, you have to enable it. In code, it's `offset_transform_enabled = true`. In the editor, it's under **Layout**. 


When getting a node's size on ready, you might actually get `Vector2.ZERO`
```gdscript
func _ready() -> void:
	var bad_size = self.get_rect().size
	self.position = self.position - bad_size / 2
	
	# the better way to do it
	self.offset_transform_enabled = true
	self.offset_transform_position_ratio = Vector2(-0.5, -0.5)
```
Then, the better way is to avoid all of the loading shenanigans, and use offset_transform_whatever. I'm not sure I got this across well enough, but hopefully I did; scale, position, and rotation are much easier when accessed with offset_transform. 


> [!NOTE] TL;DR
> When coding, turn offset_transform_enabled to true, and use the offset_transform suite of rotation, position, position_ratio, scale, etc. Trust me, it will save you from so many bugs. 

#### Sizing
Pretty simple; all control nodes have a maximum size and a minimum size. Changing the parent's size can only affect the child node if it's within the size controls.

Usually, minimum_size is more important, since an anchor preset you can choose is shrink_center, shrink_left, etc etc. 
![168](attatchments/Pasted%20image%2020261225213204.png)

If we're not running off of `Full Rect`, and we're using anything else, the sizing will usually fall to minimum size.

#### Summary (of sizing and anchors)
With sizing, and anchors, we can even start making our own UI now! Not just one where we drag labels to the correct place, but we set the anchors to be responsive!
![](attatchments/06_anchor_summary.gif)

Notice how as we resize the window, the label and button stays in the same position relative to the window size? That's exactly what we want! If we set the smallest size the game window can be, then we can also avoid issues with tiny windows; thus covering most situations your game UI would need to work in. Splendid!

You can technically leave and live your life like this (I really don't recommend it, you'll waste a lot of time with anchor points). Even though I just told you anchor points were best practice, I'm going to now teach you even better practice: containers (and other layout nodes)

> [!NOTE] Psst
> If you want to examine the scene in the summary gif, go to [this repo](https://github.com/pixelsaver/godot-guide) and check `res://scenes/anchors/anchors_example.tscn`

## Containers

> [!NOTE] Documentation
> Section based off of and builds on [this documentation page](https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html)

### Why use containers?
Let's start a control scene.
![](attatchments/start_ui_scene.gif)

There are two ways to center a node: the naive way and the smart way. For example's sake, let's pretend our control node is a TextureRect with the `icon.svg`, to make it easy to see.
![](attatchments/add_icon_rect.gif)

The naive way would be to use position and size directly; calculate the size of the screen (or viewport, as Godot likes to call it), and move it. For example, to make the icon be *200x100* at the *center of the screen*, you could do the following:
![](attatchments/01_fake_middle_texturerect.gif)

However, there's two things wrong with this approach. Firstly, control node's positions are on the *top left*, meaning we really only centered the top left corner of that image. Secondly... well, take a look:
![](attatchments/02_fake_texturerect_center_run.gif)


Say we wanted to put the TextureRect in the center. 
And yet it's dodging us left right and (not) center! This is because we used pixels and positions instead of using margins.

To make the pesky control nodes listen, containers and similar control nodes are much more suited to the task.

For example, we could make the TextureRect's parent a **CenterContainer**, which would then always keep it at the center. I'll skip the steps of how and just show you the result.
![](attatchments/03_real_texturerect_center_run.gif)


> [!NOTE] Callback
> As you can hopefully see, the icon is consistently in the center. But those with a keen eye will also notice the node is changing in size. This is because changing **Layout > Transform** is not very permanent; changing window sizes will cause the position and size to change dynamically. To govern this control node, set **Layout > minimum_size** and **Layout > maximum_size**, as is explained in Sizing and Anchors

##### Another example
The below would not be possible without a lot of coding, and yet containers make it trivial.
![https://docs.godotengine.org/en/stable/_images/container_example.gif](https://docs.godotengine.org/en/stable/_images/container_example.gif)
Example of HBoxContainer resizing children buttons.


### Container Sizing
You'll notice the TextureRect is a square again. This is because our 200x100 sizing has been *overwritten by the container*. Notice how the transform part is greyed out, and how there's a new **Container Sizing** section under **Layout**? 
![247](attatchments/Pasted%20image%2020261225203134.png)

This is because the TextureRect's sizing is now being controlled by the parent CenterContainer. 

To better show the differences in container sizing, I'm going to use VBoxContainer (a node that sorts the children in a sort of list... vertically... in a box...)
![](attatchments/07_vboxcontainer_example.gif)

This is not specific to VBoxContainer, however. Vertical and horizontal sizing have their independent options, and most containers have some sort of control over this.
- **Fill**: Ensures the control _fills_ the designated area within the container. No matter if a control _expands_ or not (see below), it will only _fill_ the designated area when this is toggled on (it is by default).
- **Expand**: Attempts to use as much space as possible in the parent container (in each axis). Controls that don't expand will be pushed away by those that do. Between expanding controls, the amount of space they take from each other is determined by the _Stretch Ratio_ (see below). This option is only available when the parent Container is of the right type, for example the _HBoxContainer_ has this option for horizontal sizing.
- **Shrink Begin** When expanding, try to remain at the left or top of the expanded area.
- **Shrink Center** When expanding, try to remain at the center of the expanded area.
- **Shrink End** When expanding, try to remain at the right or bottom of the expanded area.
- **Stretch Ratio**: The ratio of how much expanded controls take up the available space in relation to each other. A control with "2", will take up twice as much available space as one with "1".

There are lots of types of containers; instead of copy pasting the documentation here, I'd recommend you check out the visual list of containers and what they do [here](https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html#container-types). 


> [!NOTE] Theme Override
> Some containers have intrinsic settings; for example, margin container has the margins, and the HBoxContainer has a pixel separation between items. Some of them live at the top, like how HBoxContainer has `begin`, `center`, and `end` align, but it's separation is different.
> How do we change these?
> I'm going to show an example using MarginContainer but the location for these settings are going to be the same across Containers, under **Theme Overrides**
> ![](attatchments/09margin_contianer_theme_override.gif)

### Summary (of containers)
To emphasize that containers are easier, I'm going to build the same exact scene in the example, using the VBoxContainer instead of placing each manually.
![](attatchments/08_container_example_scene.gif)

To be honest, if I were to really make a menu scene, I would consider using AspectRatioContainer above the VBoxContainer, or maybe a MarginContainer to offfset the edges of the VBoxContainer, instead of using anchors. Still, I think the container method is 1) faster 2) cleaner 3) more consistent.

> [!NOTE] Psst
> If you want to examine the scene in the summary gif, go to [this repo](https://github.com/pixelsaver/godot-guide) and check `res://scenes/containers/container_example.tscn`

### Pixels vs Ratios
UNFINISHED
Containers hbox center aspect vbox margin panelcont, js copy docs for them. Also exp the expand and shrink in container sizing. and then explain an example scene, and different ways to build it. Show diff between margins and responsive https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html 
## Building a Start Screen
Let's apply what we've learned and make a start screen, something most games use!

This is what the final product will look like:
BRUH INSERT THING

First, I will draw out (I usually just imagine for simpler scenes) what I want to happen in Excalidraw (you can use Figma if you really want to map everything out). 
![](attatchments/Pasted%20image%2020261228111735.png)

Now that we have a setup in mind, lets get to work!
![](attatchments/10_make_scene.gif)

I sped it up because I didn't want to do this a bunch of times for a perfect run... haha. Anyway, hopefully this shows a little about how to make UI's in Godot; and if there's anything else you want to see in this guide or something you're confused about, fill out this form and I'll contact you on slack about it!
[Link to the form](https://forms.gle/GtmJDRUSkhaVWWDk9)
## Theming
Coming to a taiyaki near you if you want it! Otherwise, check the Godot docs if you're interested :D
### Fonts
### Assets
### StyleBox
## Interactiveness
Responsiveness and notifs https://docs.godotengine.org/en/stable/tutorials/ui/custom_gui_controls.html mouse input too

source: https://docs.godotengine.org/en/stable/classes/class_control.html
Godot propagates input events via viewports. Each [Viewport](https://docs.godotengine.org/en/stable/classes/class_viewport.html#class-viewport) is responsible for propagating [InputEvent](https://docs.godotengine.org/en/stable/classes/class_inputevent.html#class-inputevent)s to their child nodes. As the [SceneTree.root](https://docs.godotengine.org/en/stable/classes/class_scenetree.html#class-scenetree-property-root) is a [Window](https://docs.godotengine.org/en/stable/classes/class_window.html#class-window), this already happens automatically for all UI elements in your game.

Input events are propagated through the [SceneTree](https://docs.godotengine.org/en/stable/classes/class_scenetree.html#class-scenetree) from the root node to all child nodes by calling [Node._input()](https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-input). For UI elements specifically, it makes more sense to override the virtual method [_gui_input()](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-private-method-gui-input), which filters out unrelated input events, such as by checking z-order, [mouse_filter](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-property-mouse-filter), focus, or if the event was inside of the control's bounding box.

Call [accept_event()](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-method-accept-event) so no other node receives the event. Once you accept an input, it becomes handled so [Node._unhandled_input()](https://docs.godotengine.org/en/stable/classes/class_node.html#class-node-private-method-unhandled-input) will not process it.

Only one **Control** node can be in focus. Only the node in focus will receive events. To get the focus, call [grab_focus()](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-method-grab-focus). **Control** nodes lose focus when another node grabs it, or if you hide the node in focus. Focus will not be represented visually if gained via mouse/touch input, only appearing with keyboard/gamepad input (for accessibility), or via [grab_focus()](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-method-grab-focus).

Set [mouse_filter](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-property-mouse-filter) to [MOUSE_FILTER_IGNORE](https://docs.godotengine.org/en/stable/classes/class_control.html#class-control-constant-mouse-filter-ignore) to tell a **Control** node to ignore mouse or touch events. You'll need it if you place an icon on top of a button.
### Hover
### Focus
