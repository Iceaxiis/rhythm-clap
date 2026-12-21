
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
import openfl.Assets;
import states.BrowseState;
import states.StateBrowser;
import substates.StateTransition;
import util.AssetPaths;
import util.Background;
#if (cpp && desktop)
import hxdiscord_rpc.DiscordClient;
import hxdiscord_rpc.RichPresence;
#end

/*
* @author Gameaxis
* @see Geometry Dash level ID 154206790 for a diagram and original implementation
*/
class MenuState extends FlxState
{
	// TYPEIFY EVERYTHING
	public var bottomLimit:Int = 1;
	public var upperLimit:Int = 3;
	public var select:Int = 1;
	public var room:Int = 1;
	public var allowed:Bool = true;
	public var previousSelect:Int = 1;
	public var previousRoom:Int = 1;
	public var previousAllowed:Bool = true;
	public var bpm:Float = 132;
	public var currentBeat:Int = -1;
	public var lastBeat:Int = -1;
	public var beatText:FlxText;
	public var menuMusic:FlxSound;
	public var menuLogicStart:Bool = false;
	public var menuVisualsRan:Bool = false;
	public var optionVisualsRan:Bool = false;
	public var startObj:FlxText;
	public var optionObj:FlxText;
	public var quitObj:FlxText;
	public var backObj:FlxText;
	public var startX:Float;
	public var optionX:Float;
	public var quitX:Float;
	public var discordPresence:Bool = false;
	public var discordObj:FlxText;

	override public function create()
	{
		super.create();
		if (StateTransition.isTransitioning)
		{
    		StateTransition.finish();
		}
		var background = Background.create();
		add(background);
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

					FlxTween.tween(backObj, {x: FlxG.width + 100}, 0.8, {
        				ease: FlxEase.quartOut,
						onUpdate: function(_) {
							#if debug
								trace("Back X: " + backObj.x);
							#end
						},
						onComplete: function(_) {
							remove(backObj);
							remove(discordObj);
							optionVisualsRan = false;
							room = 1;
							new FlxTimer().start(0.2, function(_) {
								allowed = true;
							});
						}
    				});
					FlxTween.tween(discordObj, {x: FlxG.width + 100}, 0.8, {
						ease: FlxEase.quartOut,
						startDelay: 0.15,
					});
						FlxTween.tween(startObj, {x: startX}, 0.8, {
        					ease: FlxEase.quartOut,
							startDelay: 0.30
    					});

    					FlxTween.tween(optionObj, {x: optionX}, 0.8, {
							// i heard WARPED wart
        					ease: FlxEase.quartOut,
        					startDelay: 0.50
    					});

					FlxTween.tween(quitObj, {x: quitX}, 0.8, {
        				ease: FlxEase.quartOut,
						startDelay: 0.75
    				});
				}
				if (select == 2) {
    				#if (cpp && desktop)
    				discordPresence = !discordPresence;

    				if (discordPresence) {
        				enableDiscordPresence();
    				} else {
        				disableDiscordPresence();
    				}
    				#end
				}
			}
		}
		if (room == 1) {
			// if hovered select option
			if (startObj != null && FlxG.mouse.overlaps(startObj)) {
				select = 1;
			} else if (optionObj != null && FlxG.mouse.overlaps(optionObj)) {
				select = 2;
			} else if (quitObj != null && FlxG.mouse.overlaps(quitObj)) {
				select = 3;
			}
		}
		if (room == 2) {
    		if (backObj != null && FlxG.mouse.overlaps(backObj)) {
        		select = 1;
    		} else if (discordObj != null && FlxG.mouse.overlaps(discordObj)) {
        		select = 2;
    		}
		}

		// same goes for if select
		startObj.color = (room == 1 && select == 1) ? FlxColor.YELLOW : FlxColor.WHITE;
		optionObj.color = (room == 1 && select == 2) ? FlxColor.YELLOW : FlxColor.WHITE;
		quitObj.color = (room == 1 && select == 3) ? FlxColor.YELLOW : FlxColor.WHITE;
		if (backObj != null) {
    		backObj.color = (room == 2 && select == 1) ? FlxColor.YELLOW : FlxColor.WHITE;
		}
		if (discordObj != null) {
    		discordObj.text = "Discord Presence: " + (discordPresence ? "ON" : "OFF");

    		#if (cpp && desktop)
    		discordObj.color = (room == 2 && select == 2)
        	? FlxColor.YELLOW
        	: FlxColor.WHITE;
    		#else
    		discordObj.color = FlxColor.GRAY;
    		#end
		}
	}
	#if (cpp && desktop)
		public function enableDiscordPresence()
		{
    		DiscordClient.initialize(Assets.getText(AssetPaths.DISCORD_APP_ID__txt));

    		var presence = new RichPresence();
    		presence.setText("Main menu", "Browsing menus");
   			presence.setElapsed();

    		DiscordClient.setPresence(presence);

    		FlxG.signals.postUpdate.add(DiscordClient.update);
		}

		public function disableDiscordPresence()
		{
    		DiscordClient.shutdown();
		}
		#end
	// Idk man I just like public functions
	
	public function addMenuVisuals()
	{
    	startObj = new FlxText(FlxG.width / 2, FlxG.height / 2, 0, "Play", 16);
    	startObj.screenCenter(XY);

    	optionObj = new FlxText(FlxG.width / 2, startObj.y + startObj.height + 10, 0, "Settings", 16);
    	optionObj.screenCenter(X);

		quitObj = new FlxText(FlxG.width / 2, optionObj.y + optionObj.height + 10, 0, "Quit", 16);
    	quitObj.screenCenter(X);

    	startX = startObj.x;
    	optionX = optionObj.x;
		quitX = quitObj.x;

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
	public function addOptionVisuals()
	{
    	FlxTween.tween(startObj, {x: -300}, 0.8, {
        	ease: FlxEase.quartOut
    	});

    	FlxTween.tween(optionObj, {x: -300}, 0.8, {
        	ease: FlxEase.quartOut,
        	startDelay: 0.15
    	});

    	FlxTween.tween(quitObj, {x: -300}, 0.8, {
        	ease: FlxEase.quartOut,
        	startDelay: 0.30
    	});

    	backObj = new FlxText(FlxG.width / 2, FlxG.height / 2, 0, "Back", 16);
    	backObj.screenCenter(XY);

    	discordObj = new FlxText(
        	FlxG.width / 2,
        	backObj.y + backObj.height + 15,
        	0,
        	"Discord Presence: OFF",
        	16
    	);
    	discordObj.screenCenter(X);

    	#if !hxcpp
    		discordObj.color = FlxColor.GRAY;
    	#end

    	var backX = backObj.x;
    	var discordX = discordObj.x;

    	backObj.x = FlxG.width + 100;
    	discordObj.x = FlxG.width + 100;

    	add(backObj);
    	add(discordObj);

    	FlxTween.tween(backObj, {x: backX}, 0.8, {
        	ease: FlxEase.quartOut,
        	startDelay: 0.50
    	});

    	FlxTween.tween(discordObj, {x: discordX}, 0.8, {
       		ease: FlxEase.quartOut,
        	startDelay: 0.65
    	});
	}
	public function play() {
    	room = 0;
    	StateTransition.start(BrowseState.new);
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

			if (room == 2 && optionVisualsRan == false) {
				addOptionVisuals();
				optionVisualsRan = true;
			}

			menuLogic();
		}
    	if (menuMusic == null) return;
		#if debug
		if (FlxG.keys.justPressed.F3) {
			StateTransition.start(StateBrowser.new);
		}
		#end

    	var songPosition:Float = menuMusic.time;

    	currentBeat = Math.floor(songPosition * bpm / 60000);

		// FIXME: after song plays once and starts playing again (loop is set to true), beatHit() is never triggered again making it seem like the game died
    	if (currentBeat > lastBeat) {
        	lastBeat = currentBeat;
        	beatHit();
    	}

		if (FlxG.mouse.justPressed) {
			menuLogicStart = true;
		}
	}
}
