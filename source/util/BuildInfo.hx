package util;

class BuildInfo
{
    public static macro function getHaxeVersion():haxe.macro.Expr.ExprOf<String>
    {
        var version = haxe.macro.Context.definedValue("haxe_ver");
        return macro $v{version};
    }
}