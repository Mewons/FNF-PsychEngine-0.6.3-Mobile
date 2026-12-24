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
	var wait:Float = 2;
	var nextY:Float = 60;
	var leaving:Bool = false;

	override function create()
	{
		var raw:String = null;
		try { raw = Paths.getTextFromFile('data/discord.txt'); } catch(e:Dynamic) {}
		if (raw == null || raw.trim().length == 0)
			raw = "Chris: Jugamos?\nTu: Dale";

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
		else
		{
			var who:String = nameOf(lines[index]);
			hint.text = who.toLowerCase() == 'tu' ? '' : who + ' esta escribiendo...';
			wait -= elapsed;
			if (wait <= 0) showMessage();
		}
	}

	function showMessage()
	{
		var line:String = lines[index];
		var who:String = nameOf(line);
		var text:String = line.substr(line.indexOf(':') + 1).trim();
		var mine:Bool = who.toLowerCase() == 'tu';

		var avatar = avatarSprite(260, nextY, who, mine ? 0xFF5865F2 : 0xFFFFFFFF);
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

		if (index < lines.length)
			wait = 2.5 + lines[index].length * 0.05;
		else
		{
			FlxG.save.data.robloxUnlocked = true;
			FlxG.save.flush();
		}
	}

	function avatarSprite(x:Float, y:Float, who:String, color:Int):FlxSprite
	{
		var s = new FlxSprite(x, y);
		s.makeGraphic(88, 88, 0x00000000, true);
		var pfp = Paths.image('discord/' + who.toLowerCase());
		for (px in 0...88)
			for (py in 0...88)
			{
				var dx:Float = px - 43.5;
				var dy:Float = py - 43.5;
				if (dx * dx + dy * dy > 44 * 44) continue;
				var c:Int = color;
				if (pfp != null)
					c = pfp.bitmap.getPixel32(Std.int(px * pfp.width / 88), Std.int(py * pfp.height / 88));
				s.pixels.setPixel32(px, py, c);
			}
		s.dirty = true;
		s.setGraphicSize(44, 44);
		s.updateHitbox();
		s.antialiasing = true;
		return s;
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

	function label(x:Float, y:Float, value:String, size:Int, color:Int, width:Float = 0):FlxText
	{
		var t = new FlxText(x, y, width, value, size);
		t.setFormat(Paths.font("discord.ttf"), size, color);
		return t;
	}
}
