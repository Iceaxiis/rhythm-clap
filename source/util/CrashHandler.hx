package util;

import backend.Game;
import haxe.CallStack;
import haxe.Exception;
import openfl.display.LoaderInfo;
import openfl.events.UncaughtErrorEvent;
import util.BuildInfo;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

class CrashHandler
{
	public static final onCrash:Array<CrashInfo->Void> = [];

	public static function addListener(callback:CrashInfo->Void):Void
	{
		if (!onCrash.contains(callback))
			onCrash.push(callback);
	}

	public static function removeListener(callback:CrashInfo->Void):Void
	{
		onCrash.remove(callback);
	}

	public static var reportDirectory:String = "crash-reports";

	private static var initialized:Bool = false;
	private static var handling:Bool = false;

	public static function init(?loaderInfo:LoaderInfo):Void
	{
		if (initialized)
			return;

		initialized = true;

		if (loaderInfo != null)
		{
			loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);
		}
	}

	private static function onUncaughtError(event:UncaughtErrorEvent):Void
	{
		event.preventDefault();

		capture(event.error, "OpenFL");
	}

	public static function capture(error:Dynamic, source:String = "Unknown"):Void
	{
		if (handling)
			return;

		handling = true;

		try
		{
			var message = Std.string(error);
			var exceptionType = "Unknown";
			var stack = "";

			if (Std.isOfType(error, Exception))
			{
				var exception:Exception = cast error;

				message = exception.message;

				var cls = Type.getClass(error);

				exceptionType = cls != null ? Type.getClassName(cls) : "haxe.Exception";

				stack = exception.stack.toString();

				var previous = exception.previous;

				while (previous != null)
				{
					stack += "\n\nCaused by: ";
					stack += previous.message;
					stack += "\n";
					stack += previous.stack.toString();

					previous = previous.previous;
				}
			}
			else
			{
				var cls = Type.getClass(error);

				if (cls != null)
					exceptionType = Type.getClassName(cls);

				stack = CallStack.toString(CallStack.exceptionStack(true));
			}

			var info:CrashInfo = {
				message: message,
				exceptionType: exceptionType,
				stack: stack,
				source: source,
				timestamp: formatDate(Date.now()),
				reportPath: ""
			};

			trace("========== CRASH ==========");
			trace(info.exceptionType + ": " + info.message);
			trace(info.stack);

			#if sys
			info.reportPath = writeReport(info);
			#end

			try
			{
				for (listener in onCrash.copy())
				{
					listener(info);
				}
			}
			catch (listenerError:Dynamic)
			{
				trace("[CrashHandler] Listener failed: " + Std.string(listenerError));
			}
		}
		catch (handlerError:Dynamic)
		{
			trace("[CrashHandler] Internal error: " + Std.string(handlerError));
		}

		handling = false;
	}

	#if sys
	private static function writeReport(info:CrashInfo):String
	{
		try
		{
			if (!FileSystem.exists(reportDirectory))
				FileSystem.createDirectory(reportDirectory);

			var date = Date.now();

			var filename = "crash-" + date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate()) + "_" + pad(date.getHours()) + "."
				+ pad(date.getMinutes()) + "." + pad(date.getSeconds()) + "-client.txt";

			var path = reportDirectory + "/" + filename;

			var report = new StringBuf();

			report.add("---- ");
			report.add(Game.NAME);
			report.add(" Crash Report ----\n\n");

			report.add("Time: ");
			report.add(info.timestamp);
			report.add("\n");

			report.add("Description: ");
			report.add(info.source);
			report.add("\n\n");

			report.add(info.exceptionType);
			report.add(": ");
			report.add(info.message);
			report.add("\n\n");

			report.add("A detailed walkthrough of the error, " + "its code path and all known details follows:\n");

			report.add(repeat("-", 80));
			report.add("\n\n");

			// Head
			report.add("-- Head --\n");
			report.add("Thread: Main Thread\n");

			report.add("Source: ");
			report.add(info.source);
			report.add("\n");

			report.add("Stacktrace:\n");
			report.add(info.stack);
			report.add("\n\n");

			// System details
			report.add("-- System Details --\n");
			report.add("Details:\n");

			report.add("    Game Name: ");
			report.add(Game.NAME);
			report.add("\n");

			report.add("    Game Version: ");
			report.add(Game.VERSION);
			report.add("\n");

			report.add("    Build: ");
			report.add(Std.string(Game.BUILD));
			report.add("\n");

			report.add("    API Version: ");
			report.add(Std.string(Game.API_VERSION));
			report.add("\n");

			report.add("    Haxe Version: ");
			report.add(haxeVersion());
			report.add("\n");

			report.add("    Framework: OpenFL + HaxeFlixel\n");

			report.add("    Target: ");
			report.add(targetName());
			report.add("\n");

			report.add("    Operating System: ");
			report.add(Sys.systemName());
			report.add("\n");

			report.add("    Architecture: ");
			report.add(architectureName());
			report.add("\n");

			File.saveContent(path, report.toString());

			trace("[CrashHandler] Report saved: " + path);

			return path;
		}
		catch (e:Dynamic)
		{
			trace("[CrashHandler] Failed to save report: " + Std.string(e));

			return "";
		}
	}
	#end

	private static function formatDate(date:Date):String
	{
		return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate()) + " " + pad(date.getHours()) + ":" + pad(date.getMinutes())
			+ ":" + pad(date.getSeconds());
	}

	private static inline function pad(value:Int):String
	{
		return value < 10 ? "0" + value : Std.string(value);
	}

	private static function repeat(character:String, amount:Int):String
	{
		var result = new StringBuf();

		for (i in 0...amount)
			result.add(character);

		return result.toString();
	}

	private static function targetName():String
	{
		#if hl
		return "HashLink";
		#elseif cpp
		return "HXCPP";
		#elseif js
		return "JavaScript";
		#elseif neko
		return "Neko";
		#else
		return "Unknown";
		#end
	}

	private static function architectureName():String
	{
		#if x86_64
		return "x86_64";
		#elseif x86
		return "x86";
		#elseif arm64
		return "ARM64";
		#elseif arm
		return "ARM";
		#else
		return "Unknown";
		#end
	}

	private static function haxeVersion():String
    {
        return "Haxe " + BuildInfo.getHaxeVersion();
    }
}
