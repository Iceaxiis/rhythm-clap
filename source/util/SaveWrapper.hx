package util;

import flixel.FlxG;

class SaveWrapper {
    public var save = null;

    public function initialize() {
        save = FlxG.save.bind("RhythmClap");
        if (save == null) {
            throw new haxe.Exception("save is null");
        }
    }
    // i'm way too lazy to add add store, storeJSON, remove, removeJSON
}