package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxTimer;

// Menu principal estilo escritorio de Windows 7
class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '0.6.3';
	public static var curSelected:Int = 0;

	var names:Array<String> = ['Discord', 'Roblox', 'Computer', 'Settings'];
	var files:Array<String> = ['discord', 'roblox', 'mods', 'options'];
	var colors:Array<Int> = [0xFF5865F2, 0xFFE2231A, 0xFF3A8EE6, 0xFF808890];

	var highlight:FlxSprite;
	var message:FlxText;
	var unlocked:Bool = false;
	var busy:Bool = false;

	override function create()
	{
		#if MODS_ALLOWED
		Paths.pushGlobalMods();
		#end
		WeekData.loadTheFirstEnabledMod();

		unlocked = FlxG.save.data.robloxUnlocked == true;

		// Fondo (images/menuBG.png)
		var bg = new FlxSprite();
		var wallpaper = Paths.image('menuBG');
		if (wallpaper != null) bg.loadGraphic(wallpaper);
		else bg.makeGraphic(1, 1, 0xFF1D5FA8);
		bg.setGraphicSize(FlxG.width, FlxG.height);
		bg.updateHitbox();
		add(bg);

		// Cuadro azul de seleccion
		highlight = new FlxSprite().makeGraphic(130, 110, 0x663399FF);
		highlight.visible = false;
		add(highlight);

		// Iconos (images/mainmenu/icon_NOMBRE.png)
		for (i in 0...names.length)
		{
			var top:Float = 10 + i * 110;

			var icon = new FlxSprite(34, top + 6);
			var img = Paths.image('mainmenu/icon_' + files[i]);
			if (img != null) icon.loadGraphic(img);
			else icon.makeGraphic(72, 72, colors[i]);
			icon.setGraphicSize(72, 72);
			icon.updateHitbox();
			icon.antialiasing = ClientPrefs.globalAntialiasing;
			if (i == 1 && !unlocked)
			{
				icon.color = 0xFF555555;
				icon.alpha = 0.7;
			}
			add(icon);

			var label = new FlxText(5, top + 80, 130, names[i]);
			label.setFormat(Paths.font('discord.ttf'), 18, 0xFFFFFFFF, CENTER);
			label.setBorderStyle(OUTLINE, 0xFF000000, 1);
			add(label);
		}

		// Logo de inicio (images/mainmenu/icon_credits.png)
		var startImg = Paths.image('mainmenu/icon_credits');
		if (startImg != null)
		{
			var start = new FlxSprite(8, FlxG.height - 58).loadGraphic(startImg);
			start.setGraphicSize(56, 56);
			start.updateHitbox();
			start.antialiasing = ClientPrefs.globalAntialiasing;
			add(start);
		}

		message = new FlxText(150, 145, 700, '');
		message.setFormat(Paths.font('discord.ttf'), 24, 0xFFFFFFFF, LEFT);
		message.setBorderStyle(OUTLINE, 0xFF000000, 2);
		add(message);

		super.create();
	}

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music != null && FlxG.sound.music.volume < 0.8)
			FlxG.sound.music.volume += 0.5 * elapsed;

		if (!busy)
		{
			var back:Bool = controls.BACK;
			#if android
			if (FlxG.android.justReleased.BACK) back = true;
			#end

			if (back)
			{
				busy = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new TitleState());
			}
			else
			{
				#if mobile
				for (touch in FlxG.touches.list)
					if (touch.justPressed) tapAt(touch.x, touch.y);
				#else
				if (FlxG.mouse.justPressed) tapAt(FlxG.mouse.x, FlxG.mouse.y);
				#end
			}
		}

		super.update(elapsed);
	}

	function tapAt(x:Float, y:Float)
	{
		if (busy) return;

		// Logo de inicio = Creditos
		if (x <= 90 && y >= FlxG.height - 60)
		{
			openOption(-1);
			return;
		}

		for (i in 0...names.length)
		{
			var top:Float = 10 + i * 110;
			if (x >= 5 && x <= 135 && y >= top && y < top + 110)
			{
				if (i == 1 && !unlocked)
				{
					FlxG.sound.play(Paths.sound('cancelMenu'));
					message.text = 'Roblox esta bloqueado. Revisa Discord primero.';
				}
				else
				{
					highlight.setPosition(5, top);
					highlight.visible = true;
					openOption(i);
				}
				return;
			}
		}
	}

	function openOption(option:Int)
	{
		busy = true;
		FlxG.sound.play(Paths.sound('confirmMenu'));
		#if mobile
		mobile.Haptics.confirm();
		#end

		new FlxTimer().start(0.25, function(tmr:FlxTimer)
		{
			switch (option)
			{
				case 0:
					MusicBeatState.switchState(new DiscordState());
				case 1:
					MusicBeatState.switchState(new FreeplayState());
				case 2:
					#if MODS_ALLOWED
					MusicBeatState.switchState(new ModsMenuState());
					#end
				case 3:
					LoadingState.loadAndSwitchState(new options.OptionsState());
				default:
					MusicBeatState.switchState(new CreditsState());
			}
		});
	}
}
