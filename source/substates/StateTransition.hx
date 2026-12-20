
package substates;

import flixel.FlxG;
import flixel.FlxState;

class StateTransition
{
    public static var isTransitioning:Bool = false;

    public static function start(targetState:Void->FlxState)
    {
        if (isTransitioning)
            return;

        isTransitioning = true;

        FlxG.state.openSubState(
            new StateTransitionSubState(targetState, true)
        );
    }

    public static function finish()
    {
        if (isTransitioning)
        {
            FlxG.state.openSubState(
                new StateTransitionSubState(null, false)
            );
        }
    }

    public static function reset()
    {
        isTransitioning = false;
    }
}
