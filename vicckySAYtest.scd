"hi, this is a voice speaking that was selected by name.".say("Bruce");

"hi, dies ist hoffentlich eine deutsche Stimme, ausgesucht durch die Sprache.".say2(lang: \de);

"ls -l".unixCmdGetStdOut

"say  hello".unixCmd

"/Users/jsl/Documents/VSSC10/Say2 -v 'Victoria' hello".unixCmd

"mirá vení para acá boludo".say("Diego")


"el modo sencillo de hablar y decir cosas estúpidas y no tan babosas".say2("Jorge")

~tst = ["cosa1", "desnudo", "todo gira y se hace nudo", "babosa", "ventosa", "cuando muera, llévenme al mar", "poner una frase aun más larga que las últimas cuatro o cinco o seis"];
~vox = ["Juan", "Paulina", "Jorge"];

Routine{
	~tst.do{|texto| texto.say(["Juan", "Paulina", "Jorge"].choose);
		2.wait;
	};
	\YaAcabe.postln;
}.play;

Routine{
	20.do{|txt| var y;
		y = Synth(\default, [\freq, rrand(200, 2000)]);
		(type: \say, text: ~tst.choose, voice: ~vox.choose, wait: true  ).play;
		y.set(\gate,0);
	0.1.wait;
	}
}.play



y = Synth(\default);

y.isRunning

s.plotTree
y.set(\gate, 0)

if (

~tst.choose.say



(type: \say, text: "this is a random voice", voice: Say.voices.choose.name.postln).play;
(type: \say, text: "Anna aus Doytschland, oder Standard-stimme", voice: "Anna").play;

Pbind(
    \type, \say,
    [\voice, \text], Pseq(
        Say.voices.keep(10).collect { |vocdict| [vocdict.name, vocdict.exampleText].postln }
    ),
    \wait, true
).play;

Say.killAll;

Say.isValidLang(\en)
Say.voicesByLang("en")
Say.isValidLang(\es_MX) // any British speakers in da house?
Say.voicesByLang(\es_MX) // if yes, these ones

Say.isValidLang("pt") // alguem que fala portugues?
Say.voicesByLang(\pt).size // in my case, 3 voices

Say.voicesByLang("pt").collect(_.langName) // in my case,
-> [ pt_BR, pt_PT, pt_BR ]  // one from portugal, 2 from brazil



/// render spoken text to buffers


SayBuf.prepare( (voice: 37, text: "this is a buffered voice", bufAction: { |b| b.play }) )

SayBuf.prepare( (voice: \Victoria, text: "this is a buffered voice", bufAction: { |b| b.play }) )


SayBuf.	bufs
// see more examples in
SayBuf.help;

// say four words through buffers as quickly as possible:
(
[\Multi, \Folder, \Sunny, \Beach].do { |txt|
    SayBuf.prepare((lang: \en, text: txt.asString, bufAction: { |b|
        txt.postln;
        b.play;
    }));
};
)



	Pbind(*[out: Pseq((0..3), inf), pan: -1, degree: Pseq([0, 2, 3, 4, 6], inf), dur: 1, amp: 0.79 ]).play	