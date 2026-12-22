package;

import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.InitState;
import util.CrashHandler;

class Main extends Sprite
{
	public function new()
	{
		super();
		FlxG.autoPause = false;
		CrashHandler.init(loaderInfo);
		addChild(new FlxGame(0, 0, InitState));
	}
}
