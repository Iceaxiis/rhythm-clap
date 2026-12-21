package states;

import flixel.FlxG;
import flixel.FlxState;
import substates.StateTransition;
import util.Background;

class BrowseState extends FlxState {
    override public function create()
	{
		super.create();

		if (StateTransition.isTransitioning)
		{
    		StateTransition.finish();
		}

		// chess?
		var background = Background.create();
		add(background);
	}
	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		#if debug
		if (FlxG.keys.justPressed.F3) {
			StateTransition.start(StateBrowser.new);
		}
		#end
	}
}