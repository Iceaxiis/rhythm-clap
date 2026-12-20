package util;

import flixel.FlxG;
import flixel.addons.display.FlxBackdrop;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import openfl.display.BitmapData;
import openfl.geom.Rectangle;

class Background
{
	public static function create(tileSize:Int = 32):FlxBackdrop
	{
		var period = tileSize * 2;

		var graphic = new BitmapData(
			period,
			period,
			false,
			FlxColor.fromRGB(32, 32, 32)
		);

		var lightColor = FlxColor.fromRGB(42, 42, 42);

		for (y in 0...2)
		{
			for (x in 0...2)
			{
				if ((x + y) % 2 == 0)
				{
					graphic.fillRect(
						new Rectangle(
							x * tileSize,
							y * tileSize,
							tileSize,
							tileSize
						),
						lightColor
					);
				}
			}
		}

		var background = new FlxBackdrop(graphic);

		background.scrollFactor.set(0, 0);
		background.velocity.set(-12, -12);

		return background;
	}
}
