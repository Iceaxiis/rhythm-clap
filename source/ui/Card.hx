package ui;

import flixel.FlxBasic;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class Card extends FlxSpriteGroup
{
    // Card information
    public var cardName:String;
    public var description:String = "";

    // Main objects
    public var backgroundObj:FlxSprite;
    public var borderObj:FlxSprite;

    // Icon objects
    public var spriteObj:FlxSprite;
    public var iconBorder:FlxSprite;

    // Text objects
    public var titleObj:FlxText;
    public var descriptionObj:FlxText;

    // Dimensions
    public var cardWidth:Int;
    public var cardHeight:Int;

    // Appearance
    public var cardColor:FlxColor = 0xFF292929;
    public var borderColor:FlxColor = 0xFF484848;
    public var iconBorderColor:FlxColor = FlxColor.BLACK;

    public var borderThickness:Int = 1;
    public var iconSize:Float = 80;
    public var iconPadding:Float = 10;

    public function new(
        x:Float = 0,
        y:Float = 0,
        width:Int = 250,
        height:Int = 120,
        ?name:String = "Card",
        color:FlxColor = 0xFF292929
    )
    {
        super(x, y);

        cardName = name;
        cardWidth = width;
        cardHeight = height;
        cardColor = color;

        // Background
        backgroundObj = new FlxSprite();
        backgroundObj.makeGraphic(width, height, cardColor);

        add(backgroundObj);

        // Border
        createBorder();
    }

    private function createBorder():Void
    {
        borderObj = new FlxSprite();

        borderObj.makeGraphic(
            cardWidth,
            cardHeight,
            FlxColor.TRANSPARENT
        );

        // Top
        borderObj.pixels.fillRect(
            new openfl.geom.Rectangle(0, 0, cardWidth, borderThickness),
            borderColor
        );

        // Bottom
        borderObj.pixels.fillRect(
            new openfl.geom.Rectangle(
                0,
                cardHeight - borderThickness,
                cardWidth,
                borderThickness
            ),
            borderColor
        );

        // Left
        borderObj.pixels.fillRect(
            new openfl.geom.Rectangle(0, 0, borderThickness, cardHeight),
            borderColor
        );

        // Right
        borderObj.pixels.fillRect(
            new openfl.geom.Rectangle(
                cardWidth - borderThickness,
                0,
                borderThickness,
                cardHeight
            ),
            borderColor
        );

        borderObj.dirty = true;

        add(borderObj);
    }

    public function setCardColor(color:FlxColor):Void
    {
        cardColor = color;

        if (backgroundObj != null)
            backgroundObj.color = color;
    }

    public function setBorderColor(color:FlxColor):Void
    {
        borderColor = color;

        if (borderObj != null)
        {
            remove(borderObj, true);
            borderObj.destroy();
            borderObj = null;
        }

        createBorder();
    }

    public function setBorderThickness(thickness:Int):Void
    {
        borderThickness = Std.int(Math.max(0, thickness));

        if (borderObj != null)
        {
            remove(borderObj, true);
            borderObj.destroy();
            borderObj = null;
        }

        createBorder();
    }

    public function setIcon(
        path:String,
        size:Float = 80,
        ?border:FlxColor,
        thickness:Int = 2
    ):Void
    {
        removeIcon();

        iconSize = size;
        borderThickness = Std.int(Math.max(0, thickness));

        if (border != null)
            iconBorderColor = border;

        spriteObj = new FlxSprite();
        spriteObj.loadGraphic(path);
        spriteObj.setGraphicSize(
            Std.int(size),
            Std.int(size)
        );
        spriteObj.updateHitbox();

        iconBorder = new FlxSprite();

        updateIconBorder();

        iconBorder.x = iconPadding;
        iconBorder.y = (cardHeight - iconBorder.height) / 2;

        spriteObj.x = iconBorder.x + borderThickness;
        spriteObj.y = iconBorder.y + borderThickness;

        add(iconBorder);
        add(spriteObj);
    }

    private function updateIconBorder():Void
    {
        if (spriteObj == null || iconBorder == null)
            return;

        var thickness = borderThickness;

        iconBorder.makeGraphic(
            Std.int(spriteObj.width + thickness * 2),
            Std.int(spriteObj.height + thickness * 2),
            iconBorderColor
        );
    }

    private function removeIcon():Void
    {
        if (spriteObj != null)
        {
            remove(spriteObj, true);
            spriteObj.destroy();
            spriteObj = null;
        }

        if (iconBorder != null)
        {
            remove(iconBorder, true);
            iconBorder.destroy();
            iconBorder = null;
        }
    }

    public function updateIconPosition():Void
    {
        if (spriteObj == null || iconBorder == null)
            return;

        iconBorder.x = iconPadding;
        iconBorder.y = (cardHeight - iconBorder.height) / 2;

        spriteObj.x = iconBorder.x + borderThickness;
        spriteObj.y = iconBorder.y + borderThickness;
    }

    public function setIconPadding(padding:Float):Void
    {
        iconPadding = padding;
        updateIconPosition();
    }

    public function setIconSize(size:Float):Void
    {
        if (spriteObj == null)
            return;

        iconSize = size;

        spriteObj.setGraphicSize(
            Std.int(size),
            Std.int(size)
        );

        spriteObj.updateHitbox();

        updateIconBorder();
        updateIconPosition();
    }

    public function setIconBorderColor(color:FlxColor):Void
    {
        iconBorderColor = color;
        updateIconBorder();
    }

    public function setTitle(text:String):Void
    {
        if (titleObj != null)
        {
            remove(titleObj, true);
            titleObj.destroy();
        }

        titleObj = new FlxText(
            10,
            10,
            cardWidth - 20,
            text,
            16
        );

        titleObj.color = FlxColor.WHITE;

        add(titleObj);
    }

    public function setDescription(text:String):Void
    {
        description = text;

        if (descriptionObj != null)
        {
            remove(descriptionObj, true);
            descriptionObj.destroy();
        }

        descriptionObj = new FlxText(
            10,
            titleObj != null ? titleObj.y + titleObj.height + 5 : 35,
            cardWidth - 20,
            text,
            12
        );

        descriptionObj.color = 0xFFAAAAAA;

        add(descriptionObj);
    }

    public function flip():Void
    {
        visible = !visible;
    }

    override public function destroy():Void
    {
        super.destroy();

        spriteObj = null;
        iconBorder = null;

        backgroundObj = null;
        borderObj = null;

        titleObj = null;
        descriptionObj = null;
    }
}
