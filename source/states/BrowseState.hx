package states;

import flixel.FlxSprite;
import flixel.FlxState;
import substates.StateTransition;
import util.Background;

class BrowseState extends FlxState {
	public static var background:FlxSprite;
    override public function create()
	{
		super.create();

		// chess?
		var background = Background.create();
		add(background);
        if (StateTransition.instance.isExiting)
	    {
		    StateTransition.instance.Exit();
	    }
	}
	override public function update(elapsed)
	{
		super.update(elapsed);
	}
}