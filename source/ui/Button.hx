
package ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import haxe.io.Bytes;
import openfl.geom.Rectangle;

class Button extends FlxSpriteGroup
{

    public var id:String;

    public var buttonText:String;
    public var enabled:Bool = true;

    public var buttonWidth:Int;
    public var buttonHeight:Int;

    public var backgroundObj:FlxSprite;
    public var borderObj:FlxSprite;
    public var textObj:FlxText;

    public var idleColor:FlxColor = 0xFF292929;
    public var hoverColor:FlxColor = 0xFF454545;
    public var pressedColor:FlxColor = 0xFF181818;
    public var disabledColor:FlxColor = 0xFF202020;

    public var textColor:FlxColor = FlxColor.WHITE;
    public var hoverTextColor:FlxColor = FlxColor.WHITE;
    public var pressedTextColor:FlxColor = 0xFFCCCCCC;
    public var disabledTextColor:FlxColor = 0xFF777777;

    public var borderColor:FlxColor = 0xFF484848;
    public var hoverBorderColor:FlxColor = 0xFF777777;

    public var borderThickness:Int = 1;

    public var isHovered:Bool = false;
    public var isPressed:Bool = false;

    public var onClick:Void->Void;

    private var visualState:Int = -1;

    public function new(
        x:Float = 0,
        y:Float = 0,
        width:Int = 90,
        height:Int = 28,
        text:String = "Button",
        ?callback:Void->Void
    )
    {
        super(x, y);

        id = generateUUID();

        buttonWidth = Std.int(Math.max(1, width));
        buttonHeight = Std.int(Math.max(1, height));

        buttonText = text;
        onClick = callback;

        scale.set(1, 1);

        createBackground();
        createBorder();
        createText();

        updateVisuals(true);

        trace('[Button Created] UUID: $id | Text: $buttonText');
    }

    private function generateUUID():String
    {
        var bytes = Bytes.alloc(16);

        for (i in 0...16)
            bytes.set(i, Std.random(256));

        // UUID version 4.
        bytes.set(6, (bytes.get(6) & 0x0F) | 0x40);

        // RFC 4122 variant.
        bytes.set(8, (bytes.get(8) & 0x3F) | 0x80);

        var hex = "";

        for (i in 0...16)
        {
            hex += StringTools.hex(
                bytes.get(i),
                2
            ).toLowerCase();

            if (i == 3 || i == 5 || i == 7 || i == 9)
                hex += "-";
        }

        return hex;
    }

    private function createBackground():Void
    {
        backgroundObj = new FlxSprite(0, 0);

        backgroundObj.makeGraphic(
            buttonWidth,
            buttonHeight,
            FlxColor.WHITE
        );

        backgroundObj.color = idleColor;

        add(backgroundObj);
    }

    private function createBorder():Void
    {
        borderObj = new FlxSprite(0, 0);

        redrawBorder(borderColor);

        add(borderObj);
    }

    private function redrawBorder(color:FlxColor):Void
    {
        if (borderObj == null)
            return;

        borderObj.makeGraphic(
            buttonWidth,
            buttonHeight,
            FlxColor.TRANSPARENT
        );

        var thickness = Std.int(Math.min(
            Math.max(borderThickness, 0),
            Math.min(buttonWidth / 2, buttonHeight / 2)
        ));

        if (thickness <= 0)
            return;

        borderObj.pixels.fillRect(
            new Rectangle(0, 0, buttonWidth, thickness),
            color
        );

        borderObj.pixels.fillRect(
            new Rectangle(
                0,
                buttonHeight - thickness,
                buttonWidth,
                thickness
            ),
            color
        );

        borderObj.pixels.fillRect(
            new Rectangle(0, 0, thickness, buttonHeight),
            color
        );

        borderObj.pixels.fillRect(
            new Rectangle(
                buttonWidth - thickness,
                0,
                thickness,
                buttonHeight
            ),
            color
        );

        borderObj.dirty = true;
    }

    private function createText():Void
    {
        textObj = new FlxText(
            0,
            0,
            buttonWidth,
            buttonText,
            11
        );

        textObj.setFormat(
            null,
            11,
            textColor,
            CENTER
        );

        centerText();

        add(textObj);
    }

    private function centerText():Void
    {
        if (textObj == null)
            return;

        textObj.fieldWidth = buttonWidth;
        textObj.x = 0;
        textObj.y = (buttonHeight - textObj.height) / 2;
    }

    private function containsMouse():Bool
    {
        if (backgroundObj == null ||
            !backgroundObj.exists ||
            !backgroundObj.visible)
            return false;

        return FlxG.mouse.overlaps(backgroundObj);
    }

    private function updateVisuals(force:Bool = false):Void
    {
        if (backgroundObj == null || textObj == null)
            return;

        var newState:Int;

        if (!enabled)
            newState = 3;
        else if (isPressed)
            newState = 2;
        else if (isHovered)
            newState = 1;
        else
            newState = 0;

        if (!force && visualState == newState)
            return;

        visualState = newState;

        switch (visualState)
        {
            case 0:
                backgroundObj.color = idleColor;
                textObj.color = textColor;
                redrawBorder(borderColor);

            case 1:
                backgroundObj.color = hoverColor;
                textObj.color = hoverTextColor;
                redrawBorder(hoverBorderColor);

            case 2:
                backgroundObj.color = pressedColor;
                textObj.color = pressedTextColor;
                redrawBorder(hoverBorderColor);

            case 3:
                backgroundObj.color = disabledColor;
                textObj.color = disabledTextColor;
                redrawBorder(borderColor);
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (!exists || !visible || !active || !enabled)
        {
            isHovered = false;
            isPressed = false;

            updateVisuals();
            return;
        }

        var mouseOver = containsMouse();

        // Hover.
        if (isHovered != mouseOver)
        {
            isHovered = mouseOver;
            updateVisuals();

            trace('[Button $id] Hover: $isHovered');
        }

        // Press.
        if (mouseOver && FlxG.mouse.justPressed)
        {
            isPressed = true;
            updateVisuals();
        }

        // Release.
        if (FlxG.mouse.justReleased)
        {
            var shouldClick = isPressed && mouseOver;

            isPressed = false;
            updateVisuals();

            if (shouldClick && onClick != null)
                onClick();

            return;
        }

        // Cancel pressed state.
        if (!FlxG.mouse.pressed && isPressed)
        {
            isPressed = false;
            updateVisuals();
        }
    }

    public function setText(text:String):Void
    {
        buttonText = text;
        textObj.text = text;

        centerText();
    }

    public function setTextColor(color:FlxColor):Void
    {
        textColor = color;
        updateVisuals(true);
    }

    public function setHoverTextColor(color:FlxColor):Void
    {
        hoverTextColor = color;
        updateVisuals(true);
    }

    public function setPressedTextColor(color:FlxColor):Void
    {
        pressedTextColor = color;
        updateVisuals(true);
    }

    public function setDisabledTextColor(color:FlxColor):Void
    {
        disabledTextColor = color;
        updateVisuals(true);
    }

    public function setColor(color:FlxColor):Void
    {
        idleColor = color;
        updateVisuals(true);
    }

    public function setHoverColor(color:FlxColor):Void
    {
        hoverColor = color;
        updateVisuals(true);
    }

    public function setPressedColor(color:FlxColor):Void
    {
        pressedColor = color;
        updateVisuals(true);
    }

    public function setDisabledColor(color:FlxColor):Void
    {
        disabledColor = color;
        updateVisuals(true);
    }

    public function setBorderColor(color:FlxColor):Void
    {
        borderColor = color;
        updateVisuals(true);
    }

    public function setHoverBorderColor(color:FlxColor):Void
    {
        hoverBorderColor = color;
        updateVisuals(true);
    }

    public function setBorderThickness(thickness:Int):Void
    {
        borderThickness = Std.int(Math.max(0, thickness));
        updateVisuals(true);
    }

    public function resizeButton(width:Int, height:Int):Void
    {
        buttonWidth = Std.int(Math.max(1, width));
        buttonHeight = Std.int(Math.max(1, height));

        backgroundObj.makeGraphic(
            buttonWidth,
            buttonHeight,
            FlxColor.WHITE
        );

        textObj.fieldWidth = buttonWidth;

        centerText();

        visualState = -1;
        updateVisuals(true);
    }

    public function setEnabled(value:Bool):Void
    {
        enabled = value;

        if (!enabled)
        {
            isHovered = false;
            isPressed = false;
        }

        updateVisuals(true);
    }

    override public function destroy():Void
    {
        trace('[Button Destroyed] UUID: $id');

        super.destroy();

        backgroundObj = null;
        borderObj = null;
        textObj = null;
        onClick = null;
    }
}
