package states;

import flixel.FlxG;
import flixel.FlxState;
import states.MenuState;

class InitState extends FlxState
{
    override public function create()
    {
        super.create();

        FlxG.switchState(() -> new MenuState());
    }
}