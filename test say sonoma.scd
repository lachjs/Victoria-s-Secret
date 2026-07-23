

"you can never understand the nature of reality".say("Victoria", )

Say.voiceNames.cs

/*
 say [-v voice] [-r rate] [-o outfile [audio format options] | -n name:port | -a device] [-f file | string ...]
*/



Say.maxPIDs = 32 // default of 10

t = "you can never understand the nature of reality";


(type: \say, text: t, cmds: "-r 180").play

say -v Victoria "[[pbas 45]] you can never understand"

(type: \say, text: "[[pbas 50]]" ++ t, cmds: "-r 199").play