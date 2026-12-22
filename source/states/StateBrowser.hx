package states;

import flixel.FlxState;
import states.MenuState;
import substates.StateTransition;
import ui.Button;
import ui.Card;
import util.Background;

class StateBrowser extends FlxState
{
	override public function create():Void
	{
		super.create();

		if (StateTransition.isTransitioning)
		{
			StateTransition.finish();
		}

		add(Background.create());

		var menuCard = new Card(20, 20, 250, 120, "MenuState");

		menuCard.setTitle("MenuState");
		menuCard.setDescription("Main menu state.");

		var menuButtonObj = new Button(145, 80, 85, 26, "Go", function()
		{
			StateTransition.start(MenuState.new);
		});

		menuCard.add(menuButtonObj);
		add(menuCard);

		var testCard = new Card(20, 160, 250, 120, "TestState");

		testCard.setTitle("TestState");
		testCard.setDescription("Crash handler test suite.");

		var testButtonObj = new Button(145, 80, 85, 26, "Go", function()
		{
			StateTransition.start(TestState.new);
		});

		testCard.add(testButtonObj);
		add(testCard);

		var browseCard = new Card(290, 20, 250, 120, "BrowseState");

		browseCard.setTitle("BrowseState");
		browseCard.setDescription("Browse available content.");

		var browseButtonObj = new Button(145, 80, 85, 26, "Go", function()
		{
			StateTransition.start(BrowseState.new);
		});

		browseCard.add(browseButtonObj);
		add(browseCard);
	}
}
