z = ();

//s.options.sampleRate = 44100;
//s.waitForBoot({s.reboot});
//s.latency = 0.2;

"VictoriasSecretSound.scd".loadRelative;

~sayP = thisProcess.nowExecutingPath.dirname ++ "/";

z.vCh = 0; // speech channel
z.pitchVar = 0;
z.txts = Array.newClear;
z.path = thisProcess.nowExecutingPath.dirname++ "/texts/";
z.spid = 155;
z.sais = 75;
z.pich = 52.2283;
z.amp = 0.79;


z.introTxt = []!3;
// introduction, Arundhati Roi:
z.introTxt[0] = "\nyou can never understand the nature of brutality until you see what has been loved being smashed";
z.introTxt[1] =  "\n\n\nRemember that this bomb is Man's challenge to God. \n\nIt's worded quite simply: \n\nWe have the power to destroy everything that You have created.";
z.introTxt[2] = "\n\nI'm no city basher, \nno anti-development junkie. \n\nMerely curious.";

z.frase =  Array.newClear(8);
// 	Chomsky:
z.frase[0] = "Right at this point crucial questions arise about the nature of industrial democracy and its future - extremely important questions. \nThe survival of the species is at stake, literally. \nBut that is for another time.";
// Alain Badiou, 15 theses on contemporary art [9-15]:
z.frase[1] = "\n\n\n\n\nThe only maxim of contemporary art \nis not to be imperial. \n\nThis also means: it does not have \nto be democratic, if democracy \nimplies conformity with the imperial \nidea of political liberty.";
z.frase[2] = "\nNon-imperial art is necessarily abstract art, in this sense: \nit abstracts itself from all particularity, and formalizes \nthis gesture of abstraction.";
z.frase[3] = "\n\n\n\nThe abstraction of non-imperial art \nis not concerned with any particular \npublic or audience. \nNon-imperial art is related to a \nkind of aristocratic-proletarian \nethic: Alone, it does what it says, \nwithout distinguishing between kinds of people.";
z.frase[4] = "\n\nNon-imperial art must be \nas rigorous as a mathematical demonstration, \nas surprising as an ambush in the night, \nand as elevated as a star.";
z.frase[5] = "\n\n\nToday art can only be made from the \nstarting point of that which, as far \nas Empire is concerned, doesn't exist. \nThrough its abstraction, art renders \nthis inexistence visible. This is \nwhat governs the formal principle \nof every art: the effort to render \nvisible to everyone that which for \nEmpire doesn't exist.";
z.frase[6] = "\n\n\nSince it is sure of its ability \nto control the entire domain of the \nvisible and the audible via the laws \ngoverning commercial circulation and \ndemocratic communication, Empire no \nlonger censures anything. \nAll art, and all thought, is ruined \nwhen we accept this permission to \nconsume, to communicate and to enjoy. \nWe should become the pitiless censors of ourselves.";
z.frase[7] = "\nIt is better to do nothing \nthan to contribute to the invention \nof formal ways of rendering \nvisible that which Empire already \nrecognizes as existent.";


z.txts = [
// ...put todays news here (iraq) in order of preference
	"Syria/aljazeera_16sep18.txt",
	"Syria/alJazeera_16sep18#2.txt",
	"Syria/independent16sep_18.txt",
	"Syria/nypost16sep_18.txt",
	"food/monsanto31may13#2.txt",
	"guardian16sep_18.txt",
	"guardian16sep_18#2.txt",

	"blake.txt", "yoga1.txt", "ludwig.txt" //these are the particulars, no change
];

//----------------------------------------------------- make silables
z.zz = File.new(z.path ++ z.txts[4],"r"); // maybe more files
z.w = z.zz.readAllString;
z.zz.close;
y = List.new;
j = 0; x = "";
z.w.size.do{|i|
	x = x ++ z.w[i];
	if (i > 3, {
		if ( (z.w[i].isVowel and: (z.w[i-1].isVowel.not and: z.w[i-1].isSpace.not) ),
			{if (x.size > 2,
			{j = j + 1; y.add(x.copyRange(0, x.size-3));
			x = x.copyRange(x.size-2,x.size)
			});
		});
	});
	if (z.w[i].isSpace, {j = j + 1; y.add( x ); x = ""});
};

//--------------------------------------------make markovs:
z.m = Array.newClear(6); // 6 markov objects
z.str = Array.newClear(6); // 4 markov orders, + twice order 0th, plus main set


z.m[0] = MarkovSet.new(updateSeeds: true);
z.m[1] = MarkovSet.new(updateSeeds: true);
z.m[2] = MarkovSetN.new(order:1, updateSeeds: true);
z.m[3] = MarkovSetN.new(order:2, updateSeeds: true);
z.m[4] = MarkovSetN.new(order:3, updateSeeds: true);
z.m[5] = MarkovSet.new(updateSeeds: true);  // (main set)
z.m[5].addExits([ "!", "-", ".", ":", ";", "?"]);

z.m[0].parse(Pseq(y.asArray, inf).asStream, y.size); // 0th order: silables
z.m[1].parse(Prand(y.asArray, inf).asStream, y.size); // 0th order' (?) weirder?
z.m[1].normalize;
[4,0,5,rrand(6,9), 2, 1].do{|i| z.m[2].parseFile(z.path ++ z.txts[i])};
z.txts.do{|t|
	z.m[3].parseFile(z.path ++ t);
	z.m[4].parseFile(z.path ++ t);
};
z.m[5].parseFile(z.path ++ z.txts[1]);
[4, 0, 1, 5, 2, 3, 6, 7].do{|n| z.m[5].parseFile(z.path ++ z.txts[n])}; // order of files
z.m[5].normalize;
z.str = z.m.collect{|x| Pfsm2(x, inf).asStream };


//------------------------------------make the text for this performance
z.lineas = List.new;

//make first paragraph:
//z.f = z.w.split($.)[0];
//z.f2 = z.f.split(Char.space);
//if (z.f2.size > 24) {z.f0 = z.f2[0..rrand(16,25)].join(Char.space)} {z.f0 = z.f2};
//z.lineas.add(z.f0);
z.line1 = " ";
while { z.line1.first.isLower} { z.line1 = z.str[5].next.asString };
while { z.line1.contains(".").not } { z.line1 = z.line1 ++ z.str[5].next.asString };
z.lineas.add(z.line1);

// make bulk markov transition:
l = ""; k = ""; j = 5; z.pesos = [1,0];
z.markovLevels = [5,4]; z.dif = (z.sais / 6).reciprocal;
z.sais.do{|n| var i, rum, mx, index, test = true;
	mx = rrand(1,14); 	i = 0;
	rum = ((mx/(n+2))*(mx*3)).asInteger + 11.rand;
	if ((n <= (z.sais*0.12)) && (rum > 16)) {rum = 7 + 11.rand};
	if ((n >= (z.sais*0.25)) && (n <= (z.sais*0.5))) {rum = rrand(1,5)};
	if (j == 4) {rum = rum * [0.5,0.75,1].choose};
	if (z.markovLevels == [5,4]) {
		z.lineas.add(z.str[5].nextN(rum).join);
	}{
		if ((z.pesos.includes(1)) or: (z.pesos.includes(0.95)) or: (z.pesos.includes(0.9))) {
			var idx = z.pesos.indexOf(0.95) ? z.pesos.indexOf(1);
			z.lineas.add(z.str[z.markovLevels[idx]].nextN(rum).join);
		}{
			while {i <= rum} {
				index = z.markovLevels.wchoose(z.pesos);
				k = z.str[index].next.asString;
//		Post << "index, rum, mkvLv, pesos: " << [index, rum, z.markovLevels, z.pesos] << "\n";
				if (k.contains("nil")) {
						k = "";
		 				if ( (index > 1) && (index < 5)) {
		 					z.m[index].nextKey;
		 					z.str[index] = z.m[index].asStream;
		 					3.do{z.str[index].next};
		 				}{
		 					z.m[index].next; };
		 		};
				l = l ++ k;
				i = i + 1
			};
		};
	};
	if (l == "") {}{z.lineas.add(l)};
	z.pesos[0] = z.pesos[0] - z.dif; z.pesos[1] = z.pesos[1] + z.dif;
	if (z.pesos[0] < 0) {j = j - 1; z.pesos = [1,0]};
	if (j < 1) {if (z.pesos[0] < 0) {j = 0; z.markovLevels = [0,0]; z.pesos = [1,0]}};
	if (j == 0) {z.markovLevels = [0,0]} {z.markovLevels = [j, j-1]};
	l = "";
//Post << "mkvL: " << z.markovLevels << "   pesos: " << z.pesos << "  j: " << j << "\n"
};
rrand(4,13).do{k = k ++ z.str[5].next};			// next to last line
z.lineas.add(k);
z.lineas.add((97 + 26.rand).asAscii.asString);	// last line is a letter

//====================================================================================== GUI


z.wsize = Window.screenBounds;
~fontFactor = z.wsize.right/1100;

z.wind = Window("Victoria's Secret", z.wsize, border: true);

z.tsc = CompositeView(z.wind, z.wsize).background = Color.new(0,0,0,1);

z.scBuf = Buffer.alloc(s, 4096, 2);

z.scope = ScopeView(z.tsc, z.tsc.bounds.resizeTo(1440,400)); // 1900
z.scope.background = Color.new(0,0,0,1);
z.scope.waveColors = [Color.rand, Color.rand]; // cambiar!!
z.scope.bufnum = z.scBuf.bufnum;
z.scope.xZoom = 1; z.scope.yZoom = 1.2;
z.scope.server = s;
z.scope.start;
z.scope.style = 1;
z.scGr = Group.after(1);
z.scopeSynth = Synth(\scoup, [\bus, ~salidas, \bufnum, z.scBuf.bufnum], z.scGr, \addAfter);

z.ttex = CompositeView(z.wind, z.wsize).background = Color.new(0,0,0,0);
//z.ttex.decorator = FlowLayout(Rect(10,-500, z.wsize.right, z.wsize.bottom+120), 10 @ 10, 10 @ 10);
z.text = StaticText(z.ttex, Rect(30,-300,z.wsize.right-100, z.wsize.bottom+170));

z.text.stringColor = Color.white;
z.text.font = Font("Courier", 50* ~fontFactor);
z.text.string = "";

z.quitter = Task({
	z.wind.endFullScreen;
	z.wind.close;
	z.intro.stop;
	z.leer.stop;
	15.wait;
	0.exit
}, AppClock);

z.wind.view.keyDownAction = {|view, char|
	switch(char,
		$q, {z.quitter.play },
		27.asAscii, {z.quitter.play}
)};

//z.wind.fullScreen;
z.wind.front;

//============================================================ main task

z.leer = Task.new(
	{
		var sp, thr, pp, mmul, ampl, vol, skala, kala;
		thr = z.lineas.size * 0.12;
		mmul = 0.979; ampl = 0.55; vol = 0.75;
		sp = 75/z.spid;
		~timer = Main.elapsedTime;
		z.lineas.do{|l,i| var len,v,w,x,u;
			u = l.split($ );
			w = l.split($.);
			v = l.split($-);
			x = l.split($;);
			len = (sp*(u.size+2)) + (sp*(v.size+1)) + (sp*(x.size)) + (sp*(w.size+1));
			if (i > (thr * 3.5)) {
				~calc.(10.rand, rrand(7,10), ampl, z.pich + z.pitchVar)
			}{
				~calc.(10.rand,
					[(l.size.div(4).rand + 5.rand + 3), rrand(10,20)].wchoose([0.75, 0.25]),
					 ampl, z.pich + z.pitchVar)
			};
			~letra.play(quant:0.1);

			if (i > (thr * 0.75) ) { // calc size of font...
				pp = ((180 - l.size)/([1.8, 1.75, 1.9, 1.6].choose)).abs * (~fontFactor*0.75);
				if (l.size < 15) {
						pp = pp * [2,1.5,0.9].choose
					}{
						if (l.size < 5) {pp = pp * [4,3,2].choose}};
				if (l.size > 80) {pp = pp * [1, 0.75, 0.6].choose};
				pp = pp.clip(20, 300);
				if (i == (z.lineas.size - 1)) {pp = rrand(500,700)};
				z.text.font = Font("Courier", pp.abs);
			};
	Post << "i, l.size, pp, sp, len: "<< [i, l.size, pp, sp, len]<< "\n";
			if (i >= thr) {
				sp = sp * mmul; if (sp < 0.13) {sp = 0.13};
				z.spid = z.spid + 0.70; if (z.spid > 218) {z.spid = 218};
				z.pich = z.pich + 0.225; if (z.pich > 75) {z.pich = 75};
				vol = vol + 0.00625;
				if (pp < 15) {z.pitchVar = -3}{
						z.pitchVar =  ([-0.3,1].choose * (12 * pp.reciprocal)) };
	Post << "<<<spid, pich, thr.asInteger>>>: "<< [z.spid, z.pich, thr.asInteger]<< "\n";
			};
			case (
				{i == (thr*1.99).asInteger},{ ~calc2.(10.rand, 350, 3.25);
										kala = ~escala.play(quant: len)},
				{i == (thr*2.99).asInteger},{  z.amp = 0.75;
							skala = ~calc2.(10.rand, 500, z.amp).asEventStreamPlayer.play(quant: 2)},
				{i == (thr*4.1).asInteger}, { ~plaYer.(true,1.8)}
			);
			if	(i > (thr*3.6))	 		{ampl = ampl + 0.0014};
			z.text.string = l;

			//
			// ~string = ~sayP ++ "./say2 -v Victoria -r " ++ z.spid.round(0.1) ++ " -p " ++ (z.pich+z.pitchVar);
			// ~string = ~string ++ " -m " ++ (z.spid/[2,2.5].choose).round(0.1) ++ " -a "  ++ vol.round(0.01)++ " "++ $" ++ l++ $";
			// r {~string.unixCmd;}.play;
			//

//			(type: \say2, text: z.lineas.choose, voice: "Victoria", wait: true, wordrate: z.spid.round(0.1), voicepitch: z.pich + z.pitchVar).play;

			(type: \say2, text: l, voice: 'Victoria', wait: true, wordrate: z.spid.round(0.1), voicepitch: z.pich + z.pitchVar).play;

//			(type: \say2, text: z.lineas.choose, voice: "Bruce", wait: true, wordrate: z.spid.round(0.1), voicepitch: z.pich + z.pitchVar).play;

//			Say2.findVoice("Victoria")

			(len/10).wait;
		};
		2.wait;
		kala.stop;
		z.amp = 0.4;
		2.wait;
		z.text.string = "";
		8.wait;
		z.amp = 0.3;
		z.endingTxt = z.frase.choose;
		z.text.string = z.endingTxt;
		z.text.font = Font("Courier", 30 * ~fontFactor);

//		~string = ~sayP ++ "./say2 -v Victoria -r " ++ 200 ++ " -p " ++ 52;
//		~string = ~string ++ " -m " ++ 20 ++ " -a "  ++ 0.6 ++ " "++ $" ++ z.endingTxt ++ $";
//		r {~string.unixCmd}.play;

		(type: \say2, text: z.endingTxt, voice: 'Victoria', wait: true, wordrate: 200, voicepitch: 52).play;


		4.wait; // 11
		z.amp = 0.2;
		3.wait; // 7
		z.amp = 0.1;
		z.text.string = "";
		3.wait;
		z.amp = 0.05;
		4.wait;
		skala.stop;
		20.wait;
		~plaYer.(false);
		3.wait;
		postf("Duration: %\n", (Main.elapsedTime - ~timer).asTimeString(1).drop(3).keep(5));
		z.closeEverything.value;
		z.wind.endFullScreen;
		z.wind.close;
	},
AppClock);

z.intro = Task.new(
	{
		z.text.string = "";
		z.text.font = Font("Courier", 30 * ~fontFactor);
		3.wait;
		~calc3.(3,5); ~acord.play;
		10.wait;



		// ~string = ~sayP ++ "./say2 -v Victoria -r " ++ z.spid ++ " -p " ++ 53;
		// ~string = ~string ++ " -m " ++ rrand(80, 100) ++ " -a "  ++ 0.55 ++ " "++ $" ++ z.introTxt[0] ++ $";
		// r {~string.unixCmd;}.play;

		z.text.string = z.introTxt[0];
		(type: \say2, text: z.introTxt[0], voice: 'Victoria', wait: true, wordrate: z.spid, voicepitch: 53).play;
		1.wait; //8
		z.text.string = z.introTxt[1];

		// ~string = ~sayP ++ "./say2 -v Victoria -r " ++ z.spid ++ " -p " ++ 53;
		// ~string = ~string ++ " -m " ++ rrand(80, 100) ++ " -a "  ++ 0.55 ++ " "++ $" ++ z.introTxt[1] ++ $";
		// r {~string.unixCmd;}.play;

		(type: \say2, text: z.introTxt[1], voice: 'Victoria', wait: true, wordrate: z.spid, voicepitch: 53).play;

		4.wait; // 13
		~calc3.(3,6); ~acord.play;
		z.text.string = z.introTxt[2];

		// ~string = ~sayP ++ "./say2 -v Victoria -r " ++ z.spid ++ " -p " ++ 53;
		// ~string = ~string ++ " -m " ++ rrand(80, 100) ++ " -a "  ++ 0.55++ " "++ $" ++ z.introTxt[2] ++ $";
		// r {~string.unixCmd;}.play;

		(type: \say2, text: z.introTxt[2], voice: 'Victoria', wait: true, wordrate: z.spid, voicepitch: 53).play;

		3.wait; z.text.string = ""; // 7

		2.wait; // 8
		~calc3.(3,3); ~acord.play;
		(14 + 2.rand).wait; ~calc3.(2.5, 0); 		~acord.play;
		(22 + 3.rand).wait; ~calc3.(2, 7.rand); 	~acord.play;
		(23 + 4.rand).wait; ~calc3.(1.5, 7.rand); ~acord.play;
		(26 + 5.rand).wait; ~calc3.(1.2, 7.rand); ~acord.play;
		(28 + 6.rand).wait; ~calc3.(1, 7.rand); 	~acord.play;
		(30 + 6.rand).wait; ~calc3.(0.85, 7.rand);~acord.play;
//			(31 + 7.rand).wait; ~calc3.(0.7, 7.rand); ~acord.play;
	},
AppClock);

//======================================================Init params and executions of tasks:


z.closeEverything = {
	z.scopeSynth.free;
	z.scBuf.free;
//	(80..89).do{|i|s.sendMsg("/b_free", i)};
//	(50..59).do{|i|s.sendMsg("/b_free", i)};
};

z.intro.start;
AppClock.sched(48, {z.leer.start}); //48


// deveras se puede hacer más generalizado: hacer clases, convertir en standalone
// hacer un script para parsear las noticias (sc? -> regular expressions to format text)
// posible bajar las noticias desde sc? python? -> google API for searching the (news)web
// offer as a stand-alone downloadable app for osx which makes several kinds of topical 'pieces'
// with several kinds of formal & timbral schemes:
// 	right now its iraq/food-cartels/blake/beethoven/baghavad-gita in an arch form
//
// refine the markov method in order to have parametric control over the development of the text
//
/* 	to save:
z.lineas.writeArchive(~sayP ++ "texts/saved/16sep18@23.58[longyChida].vic");
	to load:
z.lo = Object.readArchive(~sayP ++ "texts/saved/16sep18@23.58[longyChida].vic");
*/