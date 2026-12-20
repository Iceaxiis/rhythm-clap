package substates;

// substate ception
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.FlxSubState;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class StateTransitionSubState extends FlxSubState
{
    var targetState:Void->FlxState;
    var entering:Bool;

    var blackTop:FlxSprite;
    var blackBottom:FlxSprite;

    var speed:Float = 0.85;

    public function new(targetState:Void->FlxState, entering:Bool)
    {
        super(FlxColor.TRANSPARENT);

        this.targetState = targetState;
        this.entering = entering;
    }

    override public function create()
    {
        super.create();

        blackTop = new FlxSprite(
            0,
            entering ? -FlxG.height : 0
        );

        blackTop.makeGraphic(
            FlxG.width,
            FlxG.height,
            FlxColor.BLACK
        );

        blackBottom = new FlxSprite(
            0,
            entering ? FlxG.height : 0
        );

        blackBottom.makeGraphic(
            FlxG.width,
            FlxG.height,
            FlxColor.BLACK
        );

        blackTop.scrollFactor.set(0, 0);
        blackBottom.scrollFactor.set(0, 0);

        add(blackTop);
        add(blackBottom);

        if (entering)
            animateIn();
        else
            animateOut();
    }

    function animateIn()
    {
        FlxTween.tween(
            blackTop,
            {y: 0},
            speed,
            {ease: FlxEase.quartOut}
        );

        FlxTween.tween(
            blackBottom,
            {y: 0},
            speed,
            {
                ease: FlxEase.quartOut,
                onComplete: function(_)
                {
                    FlxG.switchState(targetState);
                }
            }
        );
    }

    function animateOut()
    {
        FlxTween.tween(
            blackTop,
            {y: -FlxG.height},
            speed,
            {ease: FlxEase.quartIn}
        );

        FlxTween.tween(
            blackBottom,
            {y: FlxG.height},
            speed,
            {
                ease: FlxEase.quartIn,
                onComplete: function(_)
                {
                    StateTransition.reset();
                    close();
                }
            }
        );
    }
}
