package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxRect;
import flixel.text.FlxText;

using StringTools;

class DiscordState extends MusicBeatState
{
	var lines:Array<String> = [];
	var msgs:FlxTypedGroup<FlxSprite>;
	var hint:FlxText;
	var index:Int = 0;
	var wait:Float = 1;
	var nextY:Float = 60;
	var leaving:Bool = false;

	override function create()
	{
		var raw:String = null;
		try { raw = Paths.getTextFromFile('data/discord.txt'); } catch(e:Dynamic) {}
		if (raw == null || raw.trim().length == 0)
			raw = "Christoldo: Oe, juegas Roblox?\nTu: Ya, de una\nChristoldo: Entra a este: NOMBRE DEL JUEGO";

		for (line in raw.split('\n'))
			if (line.indexOf(':') > 0) lines.push(line.trim());

		add(background());
		msgs = new FlxTypedGroup<FlxSprite>();
		add(msgs);

		var header = background();
		header.clipRect = new FlxRect(0, 0, header.frameWidth, header.frameHeight * 40 / 762);
		add(header);

		hint = label(260, 664, '', 18, 0xFF949BA4, 740);
		add(hint);

		super.create();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (leaving) return;

		var tap:Bool = controls.ACCEPT;
		#if mobile
		for (touch in FlxG.touches.list)
			if (touch.justPressed) tap = true;
		#end

		var back:Bool = controls.BACK;
		#if android
		if (FlxG.android.justReleased.BACK) back = true;
		#end
		if (back) { leave(); return; }

		if (index >= lines.length)
		{
			hint.text = 'Toca para salir';
			if (tap) leave();
		}
		else if (isMine(nameOf(lines[index])))   // 67
{
	hint.text = 'Toca para responder';
	if (tap) showMessage();
}                                        // 71
		else
		{
			hint.text = nameOf(lines[index]) + ' esta escribiendo...';
			wait -= elapsed;
			if (wait <= 0 || tap) showMessage();
		}
	}

	function showMessage()
	{
		var line:String = lines[index];
		var who:String = nameOf(line);
		var text:String = line.substr(line.indexOf(':') + 1).trim();
		var mine:Bool = isMine(who);

		var avatar = new FlxSprite(260, nextY);
		avatar.makeGraphic(44, 44, mine ? 0xFF5865F2 : 0xFFFFFFFF);
		var name = label(322, nextY, who, 20, mine ? 0xFF8EA1FF : 0xFFFFFFFF);
		var body = label(322, nextY + 26, text, 22, 0xFFDBDEE1, 680);
		msgs.add(avatar);
		msgs.add(name);
		msgs.add(body);

		nextY += Math.max(64, body.height + 42);
		if (nextY > 655)
		{
			var extra:Float = nextY - 655;
			for (s in msgs.members) s.y -= extra;
			nextY = 655;
		}

		FlxG.sound.play(Paths.sound('scrollMenu'));
		index++;
		wait = 1.5;

		if (index >= lines.length)
		{
			FlxG.save.data.robloxUnlocked = true;
			FlxG.save.flush();
		}
	}

	function background():FlxSprite
	{
		var s = new FlxSprite();
		s.loadGraphic(Paths.image('discordBG'));
		s.setGraphicSize(1280, 720);
		s.updateHitbox();
		return s;
	}

	function leave()
	{
		leaving = true;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		MusicBeatState.switchState(new MainMenuState());
	}

	function nameOf(line:String):String
		return line.substr(0, line.indexOf(':')).trim();

	function isMine(who:String):Bool
		return who.toLowerCase() == 'tu';

	function label(x:Float, y:Float, value:String, size:Int, color:Int, width:Float = 0):FlxText
	{
		var t = new FlxText(x, y, width, value, size);
		t.setFormat(Paths.font("vcr.ttf"), size, color);
		return t;
	}
}
