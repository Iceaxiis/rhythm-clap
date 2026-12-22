package states;

import flixel.FlxG;
import flixel.FlxState;
import haxe.Exception;
import substates.StateTransition;
import util.CrashHandler;
import util.CrashInfo;

class TestState extends FlxState {
	override public function create()
	{
		super.create();

		if (StateTransition.isTransitioning)
		{
			StateTransition.finish();
		}

		CrashHandler.addListener(onCrash);

		trace("[Test] Starting crash handler tests");

		testBasic();
		testChained();
		testDynamic();
		testMultiple();
		testSignal();

		trace("[Test] All tests finished");
	}

	function testBasic()
	{
		trace("[Test] Basic exception");

		try {
			throw new Exception("Basic test exception");
		}
		catch (e:Exception) {
			CrashHandler.capture(e, "Test.Basic");
		}
	}

	function testChained()
	{
		trace("[Test] Chained exception");

		try {
			try {
				throw new Exception("Original exception");
			}
			catch (e:Exception) {
				throw new Exception("Chained exception", e);
			}
		}
		catch (e:Exception) {
			CrashHandler.capture(e, "Test.Chained");
		}
	}

	function testDynamic()
	{
		trace("[Test] Dynamic error");

		CrashHandler.capture(
			"Dynamic test error",
			"Test.Dynamic"
		);
	}

	function testMultiple()
	{
		trace("[Test] Multiple exceptions");

		for (i in 0...3) {
			CrashHandler.capture(
				new Exception('Test exception #$i'),
				"Test.Multiple"
			);
		}
	}

	function testSignal()
	{
		trace("[Test] Signal notification");

		CrashHandler.capture(
			new Exception("Signal test"),
			"Test.Signal"
		);
	}

	function onCrash(info:CrashInfo)
	{
		trace('[Test] Captured: ${info.exceptionType}: ${info.message}');
		trace('[Test] Report: ${info.reportPath}');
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

	override public function destroy()
	{
		CrashHandler.removeListener(onCrash);
		super.destroy();
	}
}
