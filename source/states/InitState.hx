package states;

import flixel.FlxG;
import flixel.FlxState;
import haxe.Timer;
import states.MenuState;
import substates.StateTransition;

class InitState extends FlxState {
    override public function create() {
        var start = Timer.stamp();

        FlxG.plugins.addPlugin(new StateTransition());
        var elapsed = Timer.stamp() - start;
        trace('Approximative time in InitState: ${elapsed * 1000}ms');

        FlxG.switchState(() -> new MenuState());
    }
}