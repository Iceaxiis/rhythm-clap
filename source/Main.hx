package;

import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.InitState;

class Main extends Sprite
{
	public function new()
	{
		super();
		FlxG.autoPause = false;
		addChild(new FlxGame(0, 0, InitState));
	}
}
