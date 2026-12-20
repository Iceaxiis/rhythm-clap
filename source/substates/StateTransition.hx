package substates;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class StateTransition extends FlxBasic
{
	public static var instance:StateTransition;

	public var blackScreenTop:FlxSprite;
	public var blackScreenBottom:FlxSprite;

	public var transitionSpeed:Float = 0.85;

	public var isEntering:Bool = false;
	public var isExiting:Bool = false;

	public var targetState:Void->FlxState;

	public function new()
	{
		super();

		instance = this;

		blackScreenTop = new FlxSprite(-0, -FlxG.height);
		blackScreenTop.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		blackScreenTop.scrollFactor.set(0, 0);

		blackScreenBottom = new FlxSprite(0, FlxG.height);
		blackScreenBottom.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		blackScreenBottom.scrollFactor.set(0, 0);

		blackScreenTop.visible = false;
		blackScreenBottom.visible = false;
	}

	public static function initialize()
	{
		if (instance == null)
		{
			FlxG.plugins.addPlugin(new StateTransition());
		}
	}

	public static function start(newState:Void->FlxState)
	{
		initialize();

		if (instance.isEntering || instance.isExiting) return;

		instance.targetState = newState;
		instance.Enter();
	}

	public function Enter()
	{
		isEntering = true;

		blackScreenTop.visible = true;
		blackScreenBottom.visible = true;

		FlxTween.tween(blackScreenTop, {y: 0}, transitionSpeed, {
			ease: FlxEase.quartOut
		});

		FlxTween.tween(blackScreenBottom, {y: 0}, transitionSpeed, {
			ease: FlxEase.quartOut,
			onComplete: function(_)
			{
				isEntering = false;
				isExiting = true;

				FlxG.switchState(targetState);
			}
		});
	}

	public function Exit()
	{
		FlxTween.tween(blackScreenTop, {y: -FlxG.height}, transitionSpeed, {
			ease: FlxEase.quartIn
		});

		FlxTween.tween(blackScreenBottom, {y: FlxG.height}, transitionSpeed, {
			ease: FlxEase.quartIn,
			onComplete: function(_)
			{
				isExiting = false;

				blackScreenTop.visible = false;
				blackScreenBottom.visible = false;

				targetState = null;
			}
		});
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		if (isEntering || isExiting)
		{
			blackScreenTop.draw();
			blackScreenBottom.draw();
		}
	}
}