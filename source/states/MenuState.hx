package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import util.AssetPaths;

/*
* @author Gameaxis
* @see Geometry Dash level ID 154206790 for a diagram and original implementation
*/
class MenuState extends FlxState
{
	public var bottomLimit = 1;
	public var upperLimit = 3;
	public var select = 1;
	public var room = 1;
	public var allowed = true;
	public var previousSelect = 1;
	public var previousRoom = 1;
	public var previousAllowed = true;
	public var bpm:Float = 132;
	public var currentBeat:Int = -1;
	public var lastBeat:Int = -1;
	public var beatText:FlxText;
	public var menuMusic:FlxSound;
	public var menuLogicStart = false;
	public var menuVisualsRan = false;
	public var startObj:FlxText;
	public var optionObj:FlxText;
	public var quitObj:FlxText;

	override public function create()
	{
		super.create();
		FlxG.sound.playMusic(AssetPaths.Menu__ogg, null, 1, true);
		menuMusic = FlxG.sound.music;
		menuMusic.volume = 0;
		menuMusic.fadeIn(1, 0, 1);
		beatText = new FlxText(0, 100, 0, "RHYTHM CLAP", 32);
		beatText.screenCenter(X);
		add(beatText);
	}

	public function menuLogic()
	{
		if (select != previousSelect || room != previousRoom || allowed != previousAllowed) {
			trace(room, select, allowed);
		}
		previousSelect = select;
		previousRoom = room;
		previousAllowed = allowed;

		if (FlxG.keys.justPressed.D) {
			if (select != upperLimit) {
				select += 1;
			}
		}
		if (FlxG.keys.justPressed.A) {
			if (select != bottomLimit) {
				select -= 1;
			}
		}
		if (FlxG.keys.justPressed.SPACE || FlxG.mouse.justPressed) {
			if (room == 1 && allowed == true) {
				if (select == 1) {
					play();
				}
				if (select == 2) {
					room = 2;
					select = 1;
				}
				if (select == 3) {
    				var blackScreen = new FlxSprite(0, 0);
    				blackScreen.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
    				blackScreen.scrollFactor.set(0, 0);
    				blackScreen.alpha = 0;
    				blackScreen.cameras = [FlxG.camera];

    				add(blackScreen);

    				FlxTween.tween(blackScreen, {alpha: 1}, 0.85, {
        				ease: FlxEase.linear,
        				onComplete: function(_) {
            				FlxG.sound.music.stop();

        					#if desktop
            				Sys.exit(0);
            				#else
            				FlxG.switchState(new flixel.FlxState());
            				#end
        				}
    		  		});
				}
			}
			else if (room == 2) {
				if (select == 1) {
					// Just like the original implementation, it toggles two instant count
					// (in this case, it's a variable called allowed since Haxe 
					// cannot toggle entire sections of code) off
					// and then on to prevent
					// a bug in which option 1, room 1,
					// is clicked automatically
					room = 1;
					allowed = false;
					new FlxTimer().start(0.2, function(_) {
						allowed = true;
					});
				}
			}
		}
		if (room == 1) {
			// if hovered select option
			if (FlxG.mouse.overlaps(startObj)) {
				select = 1;
			} else if (FlxG.mouse.overlaps(optionObj)) {
				select = 2;
			} else if (FlxG.mouse.overlaps(quitObj)) {
				select = 3;
			}
		}

		// same goes for if select
		startObj.color = (room == 1 && select == 1) ? FlxColor.YELLOW : FlxColor.WHITE;
		optionObj.color = (room == 1 && select == 2) ? FlxColor.YELLOW : FlxColor.WHITE;
		quitObj.color = (room == 1 && select == 3) ? FlxColor.YELLOW : FlxColor.WHITE;
	}
	// Idk man I just like public functions
	
public function addMenuVisuals()
{
    	startObj = new FlxText(FlxG.width / 2, FlxG.height / 2, 0, "Play", 16);
    	startObj.screenCenter(XY);

    	optionObj = new FlxText(FlxG.width / 2, startObj.y + startObj.height + 10, 0, "Settings", 16);
    	optionObj.screenCenter(X);

		quitObj = new FlxText(FlxG.width / 2, optionObj.y + optionObj.height + 10, 0, "Quit", 16);
    	quitObj.screenCenter(X);

    	var startX = startObj.x;
    	var optionX = optionObj.x;
		var quitX = quitObj.x;

    	startObj.x = FlxG.width + 100;
 		optionObj.x = FlxG.width + 100;
		quitObj.x = FlxG.width + 100;

    	add(startObj);
    	add(optionObj);
		add(quitObj);

    	// slide them
    	FlxTween.tween(startObj, {x: startX}, 0.8, {
        	ease: FlxEase.quartOut
    	});

    	FlxTween.tween(optionObj, {x: optionX}, 0.8, {
			// i heard nether wart
        	ease: FlxEase.quartOut,
        	startDelay: 0.15
    	});

		FlxTween.tween(quitObj, {x: quitX}, 0.8, {
        	ease: FlxEase.quartOut,
			startDelay: 0.30
    	});
	}
	public function play() {
		room = -1;
		trace("playing game");
	}
	public function beatHit()
	{
    	FlxTween.cancelTweensOf(beatText.scale);

    	beatText.scale.set(1.15, 1.15);

    	FlxTween.tween(beatText.scale, {
        	x: 1,
     		y: 1
    	}, 0.15, {
        ease: FlxEase.cubeOut
    	});
	}
	override public function update(elapsed:Float)
	{
    	super.update(elapsed);

		if (menuLogicStart == true) {
			if (menuVisualsRan == false) {
				addMenuVisuals();
				menuVisualsRan = true;
			}
			menuLogic();
		}
    	if (menuMusic == null) return;

    	var songPosition:Float = menuMusic.time;

    	currentBeat = Math.floor(songPosition * bpm / 60000);

    	if (currentBeat > lastBeat) {
        	lastBeat = currentBeat;
        	beatHit();
    	}

		if (FlxG.mouse.justPressed) {
			menuLogicStart = true;
		}
	}
}
