z.func = Array.newClear(10); z.fonk = Array.newClear(10);
z.bufs = Array.newClear(10);
~salidas = 2;							//change to 2 to separate sc from speech

z.muls = 150.multiples(3,5,7,11);
z.func[0] = z.muls.collect({|i| i.cos/i.sin}); // a spectrum!!
z.func[1] = z.muls.collect({|i| (i.sin)/i}); // impulse response
z.func[2] = 2000.multiples(11,13,17,23).collect({|i| (i.tan).pow(2).tan});
z.func[3] = 75.multiples(3,7,13,19).collect({|i| i.cos/(1-((i.tan).pow(2)))});
z.func[4] = 700.multiples(7,11,19).collect({|i| i.log/(1-i)}).reciprocal.reverse;
z.func[4] = z.func[4].collect({|i| i.cos/i.sin});
z.func[5] = 25.multiples(3,5,7,11).collect({|i| (1+(i.log)/1+3.log)}.cos.cubed);
z.func[6] = Harmonics.new(200).sine(190,0.25pi);
z.func[6] = z.func[6].collect({|i| i.cos/(1-((i.tan).pow(2)))});
z.func[7] = Harmonics.new(30).formant(15,10);
z.func[7] = z.func[7].collect({|i| i.cos/(1-((i.tan).pow(2)))});
z.func[8] = Harmonics.new(50).exprand.cubed;
z.func[9] = Harmonics.new(20).geom(0.5);
z.func[9] = z.func[9].collect({|i| (i.sin)/i}*0.3);
z.fonk = z.func[2..6] ++ z.func[8..];
//z.func.size.do{|i| s.sendMsg("/b_alloc", 80+i, 256)};
//z.func.do{|f, i| z.bufs[i] = Buffer.alloc(s, 256, 1) };
//z.func.do{|fun, i| z.bufs[i].sine1(fun) };
//z.bnum = z.bufs.collect{|x| x.bufnum};
z.func.size.do{|i| s.sendMsg("/b_alloc", 80+i, 256)};
z.func.do{|fun, i| s.performList(\sendMsg, \b_gen, 80+i, \sine1, 7, fun)};
z.fonk.size.do{|i| s.sendMsg("/b_alloc", 50+i, 4096)};
z.fonk.do{|fun, i| s.performList(\sendMsg, \b_gen, 50+i, \sine1, 7, fun)};

SynthDef("wavesines", {|freq =440, freq2= 660, freq3=880, timbre = 80, timbre2 = 81,
										out = 2, envscale = 1, amp=1, raro =0.001|
	var sig, sigL, sigR, envelope, rm3, rm4, rmL, rmR;
	var env1, env2;
	envelope = Env.adsr(0.35, 2.5, 1, 3, 1, -4);
	env1 = EnvGen.ar(envelope, Impulse.kr(raro), 1, timeScale: envscale, doneAction: 2);
	env2 = EnvGen.ar(envelope, Impulse.kr(raro*1.5),1,timeScale: envscale*0.7, doneAction: 2);
	sigL = VOsc3.ar(timbre, freq, freq2, freq3);
	sigR = VOsc3.ar(timbre2, freq, freq3, freq2);
	rmL = sigL * (sigR * 0.1);
	rmR = sigR * (sigL * 0.2);
	sig = [ Mix.new([sigL, rmR]) * env1, Mix.new([sigR, rmL]) * env2];
	out = Out.ar(out, sig * amp)
}).store;

SynthDef("stereoplayer", { | out = 2, buffer = 1, amp = 1 | Out.ar(out, DiskIn.ar(2, buffer)*amp)}).store;

z.pathSound = thisProcess.nowExecutingPath.dirname ++ "/vikscapeNiceDos.wav";
 ~buff = Buffer.cueSoundFile(s, z.pathSound, 0,2,65536);
~plaYer = {|run = false, amp = 1|
		if (run) {if (~buff.class == Buffer) {~buff.close};
		     ~buff = Buffer.cueSoundFile(s, z.pathSound, 0,2,65536);
			~soundskeip = Synth.new( \stereoplayer,
					[\out, ~salidas, \buffer, ~buff.bufnum, \amp, amp],1,\addToTail);
		}{
			if (~soundskeip.class == Synth) {~soundskeip.free};
			~buff.close; ~buff.free}
};


SynthDef(\scoup, {|bus, bufnum| var i = In.ar(bus,2); ScopeOut2.ar(i, bufnum, 2048, 1024);}).add;


~v_ah = [167,185, 342,390, 513, 577, 759, 842, 998,1199]; //ah
~v_ou = [180,356,377,572, 659, 758, 841, 1021, 1716, 2843]; //ou
~v_eh = [196, 383, 572, 725, 781, 973, 2562, 2759, 2843,3107]; //eh
~v_uh = [188,379,572,764,957, 1152,1345, 1439, 3023, 4042]; // uh
~v_o  = [198, 391, 590, 686, 784, 984, 1168, 1238, 1551, 2716,2966,3997]; // o
~v_oh = [192, 203, 402, 602, 799, 1006, 1201,3018]; // oh
~v_i  = [169, 188, 505, 573, 764, 850, 949, 1199, 1397, 2882]; //"i" en inglés
~v_u  = [161, 204, 318, 408, 477, 572, 816, 2375, 2570, 2753, 3936]; //u
~v_ee = [196, 393, 590, 786, 2745, 2974, 3143, 3328, 3708, 3918, 4509]; //ee inglish
~v_em = [145, 176, 194, 292, 390, 442, 586, 708, 782, 891, 978, 1069, 1926, 2356, 2533]; //em
~vocals = [~v_ah, ~v_ou, ~v_eh,~v_uh,~v_o, ~v_oh, ~v_i, ~v_u, ~v_ee, ~v_em];

~voichz = [ 	[ 167, 390, 759, 185, 513, 842, 342, 577, 998, 390 ],
			[ 180, 572, 841, 356, 659, 1021, 377, 758, 1716, 572 ],
			[ 196, 725, 2562, 383, 781, 2759, 572, 973, 2843, 725 ],
			[ 188, 764, 1345, 379, 957, 1439, 572, 1152, 3023, 764 ],
			[ 198, 686, 1168, 391, 784, 1238, 590, 984, 1551, 686 ],
			[192,580,770,384,840,1306,424,1075,1721],
			[200, 840, 1200, 420, 1000, 1270, 800, 1100, 1410],
			[300,800,1500,350,1100,2650,700,1150,3000]
		];

~calc = {|i, q = 10, amp = 1, pich = 52.2283| var dif;
	dif = ((~vocals[i][0] - pich.midicps).abs / ~vocals[i][0]) + 1;
	~freqs = ((~vocals[i] * dif) ++ (~vocals[10.rand] * dif)).flatten;
//Post << "q, ran: " << [q,ran] << "\n"; // El corán??? ay nanita...
	~durations = ~freqs.collect({|i| ~freqs[0]/i});
	~letra = Ppar([
		Pbind(
			\instrument, \wavesines, \amp, amp, \out, ~salidas,
			\timbre, Pwhite(80.0,90.0,q),\timbre2, Pwhite(80,90,q),
			\dur, ~durations.last,\envscale, 0.45,
			\freq, ~freqs[0], \freq2, Pxrand(~freqs, inf), \freq3, Prand(~freqs,inf)),
		Pbind(
			\instrument, \wavesines, \amp, amp, \out, ~salidas,
			\timbre, Pwhite(80.0,90.0,q),\timbre2, Pwhite(80,90,q),			\dur, Prand(~durations/2,q), \envscale, 0.95,
			\freq, ~freqs[1], \freq2, Pxrand(~freqs, inf), \freq3, Prand(~freqs,inf)),
		Pbind(
			\instrument, \wavesines, \amp, amp, \out, ~salidas,
			\timbre, Pwhite(80.0,90.0,q),\timbre2, Pwhite(80,90,q),			\dur, Prand(~durations, q), \envscale, 0.6,
			\freq, Prand(~freqs,inf), \freq2, Pxrand(~freqs, inf), \freq3, ~freqs.last)
		]);
};
~calc2 = {|i, ran = 10, amp = 1|
	~miqro = ~vocals.flatten(1);
	~freqsE = (~vocals[i] ++ ~vocals[10.rand]).flatten;
	~durations2 = ~freqsE.collect({|i| ~freqsE[0]/i});
	~micro = ~durations2.collect({|d|((~freqsE[0])*d.reciprocal).cpsmidi.round(0.001) });

// escala
	~miq = Pxrand(~miqro, ran).asStream;
	~miqs = Pseq(~micro, inf).asStream;
	~drq = Pseq( ~micro.reciprocal * 180, inf).asStream;
// laskala
	~mik = Prand(~micro.reverse, ran).asStream;
	~drq2 = Pseq( ~micro.reciprocal * 100 , inf).asStream;
	~escala = Ppar([
		Pbind(
			\instrument, \wavesines, \timbre, 50, \timbre2, 51,
			\dur, ~drq, \envscale, 1, \amp, amp, \out, ~salidas,
			\freq, ~miqs*0.0625, \freq2, ~miq*0.25, \freq3, ~miq*0.5),
		Pbind(
			\instrument, \wavesines, \timbre, 52, \timbre2, 53,
			\dur, ~drq*0.5, \envscale, 0.75, \amp, amp, \out, ~salidas,
			\freq, ~miq*0.25, \freq2, ~miqs*0.25, \freq3, ~miqs*0.03125)
		]);

	~laskala = Ppar([
		Pbind(
			\instrument, \wavesines, \timbre, 54, \timbre2, 55,
			\dur, ~drq2*2, \envscale, Pwhite(0.5, 1),
			\amp, Pfunc{z.amp} + Pbrown((z.amp/5).neg, z.amp/5, z.amp/20), \out, ~salidas,
			\freq, ~mik*2, \freq2, ~mik*0.2, \freq3, ~mik*5),
		Pbind(
			\instrument, \wavesines, \timbre, Pwhite(50,59), \timbre2, Pwhite(50,59),
			\dur, ~drq2*1.5, \envscale, Pwhite(1.5, 4),
			\amp, Pfunc{z.amp} + Pbrown((z.amp / 3).neg, z.amp/3, z.amp/30), \out, ~salidas,
			\freq, ~mik*9, \freq2, ~mik*0.33, \freq3, ~mik*6)
		]);
};
~calc3 = {| amp = 1, voiz = 1|
	~rarz = Prand(#[0.001, 0.001, 0.0009, 0.0011, 0.001, 0.001], inf).asStream;
	~voich = Pseq(~voichz[voiz], inf).asStream;
	~acord = Ppar([
		Pbind(\instrument, \wavesines, \timbre, 50, \timbre2, 51,
			\dur, Pseq([5,6,4], 3), \envscale, 4, \amp, amp, \raro, ~rarz,
			\freq, ~voich, \freq2, ~voich, \freq3, ~voich, \out, ~salidas),
		Pbind(\instrument, \wavesines, \timbre, 52, \timbre2, 53,
			\dur, Pseq([6,4,5], 3), \envscale, 3, \amp, amp, \raro, ~rarz,
			\freq, ~voich, \freq2, ~voich, \freq3, ~voich, \out, ~salidas),
		Pbind(\instrument, \wavesines, \timbre, 54, \timbre2, 55,
			\dur, Pseq([4,5,6], 3), \envscale, 2.5, \amp, amp, \raro, ~rarz,
			\freq, Prand(~voichz[7.rand], 3), \freq2, Prand(~voichz[7.rand], 3),
			\freq3, Pxrand(~voichz[7.rand], 3), \out, ~salidas)
	]);
}