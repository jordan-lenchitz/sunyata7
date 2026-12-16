SUN7MLLP ; śūnyatā7 native pure-mumps mllp over yottadb SOCKET devices
 ; $C(11) strikes the bell, $C(28,13) closes with a bow
 ;
 Q
 ;
WRAP(WIRE) ; wrap CR-delimited hl7 wire payload in MLLP frame
 Q $C(11)_WIRE_$C(28,13)
 ;
UNWRAP(FRAME) ; strip leading VT ($C(11)) and trailing FS/CR ($C(28,13))
 N S
 S S=FRAME
 I $E(S,1)=$C(11) S S=$E(S,2,$L(S))
 F  Q:S=""  Q:($E(S,$L(S))'=$C(13))&($E(S,$L(S))'=$C(28))  S S=$E(S,1,$L(S)-1)
 Q S
 ;
LINES2WIRE(LINES) ; join LINES(1..n) with HL7 CR ($C(13))
 N I,OUT,L
 S OUT="",I=0
 F  S I=$O(LINES(I)) Q:'I  D
 . S L=$$STRIPCR^SUN7PARSE(LINES(I))
 . Q:L=""
 . S OUT=OUT_L_$C(13)
 Q OUT
 ;
WIRE2LINES(WIRE,LINES) ; split CR/LF wire payload into LINES(1..n)
 N CLEAN,N,I,PART,CNT
 K LINES
 S CLEAN=$TR(WIRE,$C(10),$C(13))
 S N=$L(CLEAN,$C(13)),CNT=0
 F I=1:1:N D
 . S PART=$P(CLEAN,$C(13),I)
 . Q:PART=""
 . S CNT=CNT+1,LINES(CNT)=PART
 S LINES=CNT
 Q
 ;
SERVE(PORT,MAXMSGS,QUIET,HANDLER) ; listen on TCP port and process MLLP frames
 N DEV,SERVED,DONE,EV,HND,RAW,WIRE,LINES,REPLY,RWIRE,OPENED,WAITTO
 S PORT=+$G(PORT) I 'PORT S PORT=2575
 S MAXMSGS=+$G(MAXMSGS)
 S QUIET=+$G(QUIET)
 S HANDLER=$G(HANDLER,"ADT")
 S WAITTO=$S(MAXMSGS>0:15,1:60)
 S DEV="MLLPSRV"_$J
 ;
 ; open passive listener socket with MLLP closing delimiter $C(28,13)
 S OPENED=0
 O DEV:(ZLISTEN=PORT_":TCP":ATTACH="L":DELIMITER=$C(28,13):CHSET="UTF-8"):5:"SOCKET"
 I $T S OPENED=1
 I 'OPENED D  Q
 . I 'QUIET U $P W "śūnyatā7 mllp: could not bind port ",PORT,!
 ;
 U DEV
 W /LISTEN(5)
 S ^SUN7("MLLP",PORT,"READY")=$J
 I 'QUIET U $P W "śūnyatā7 mllp listening on :",PORT,$S(MAXMSGS>0:" (max "_MAXMSGS_")",1:""),!
 ;
 S SERVED=0,DONE=0
 F  Q:DONE  D
 . U DEV:(SOCKET="L")
 . W /WAIT(WAITTO)
 . I $KEY="" D  Q
 . . I MAXMSGS>0 S DONE=1
 . S EV=$P($KEY,"|",1)
 . S HND=$P($KEY,"|",2)
 . Q:EV'="CONNECT"
 . ; handle frames on this connection
 . D HANDLECONN(DEV,HND,HANDLER,MAXMSGS,.SERVED,.DONE,QUIET)
 . C DEV:(SOCKET=HND)
 . I (MAXMSGS>0)&(SERVED'<MAXMSGS) S DONE=1
 ;
 K ^SUN7("MLLP",PORT,"READY")
 C DEV
 I 'QUIET U $P W "śūnyatā7 mllp closed after ",SERVED," frame(s)",!
 Q
 ;
HANDLECONN(DEV,HND,HANDLER,MAXMSGS,SERVED,DONE,QUIET) ; read/reply frames on one socket
 N RAW,WIRE,LINES,REPLY,RWIRE,CDONE
 N $ETRAP S $ETRAP="S $ECODE="""",CDONE=1 Q"
 U DEV:(SOCKET=HND:DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8")
 S CDONE=0
 F  Q:CDONE!DONE  D
 . S RAW=""
 . R RAW:5
 . I $ZEOF,RAW="" S CDONE=1 Q
 . I '$T,RAW="" S CDONE=1 Q
 . I RAW="" S CDONE=1 Q
 . S WIRE=$$UNWRAP(RAW)
 . Q:WIRE=""
 . D WIRE2LINES(WIRE,.LINES)
 . K REPLY
 . I HANDLER="MONK" D RESPOND^SUN7MONK(.LINES,.REPLY)
 . I HANDLER'="MONK" D HANDLE^SUN7ADT(.LINES,.REPLY)
 . S RWIRE=$$LINES2WIRE(.REPLY)
 . U DEV:(SOCKET=HND:DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8")
 . W $C(11)_RWIRE,!
 . S SERVED=SERVED+1
 . I 'QUIET U $P W "  [",SERVED,"] handled ",$G(LINES(1)),!
 . I (MAXMSGS>0)&(SERVED'<MAXMSGS) S DONE=1
 Q
 ;
SERVEBG(PORT,MAXMSGS,HANDLER) ; background JOB entrypoint
 N $ETRAP S $ETRAP="S $ECODE="""" K ^SUN7(""MLLP"",$G(PORT),""READY"") ZHALT 0"
 D SERVE($G(PORT,2575),$G(MAXMSGS,1),1,$G(HANDLER,"ADT"))
 ZHALT 0
 Q
 ;
SEND(HOST,PORT,LINES,REPLY) ; send one MLLP-framed message and read unwrapped ACK
 N DEV,WIRE,RAW,RWIRE
 K REPLY
 S HOST=$G(HOST,"127.0.0.1")
 S PORT=+$G(PORT) I 'PORT S PORT=2575
 S DEV="MLLPCLI"_$J
 O DEV:(CONNECT=HOST_":"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 I '$T Q 0
 S WIRE=$$LINES2WIRE(.LINES)
 U DEV
 W $C(11)_WIRE,!
 R RAW:5
 C DEV
 S RWIRE=$$UNWRAP(RAW)
 I RWIRE="" Q 0
 D WIRE2LINES(RWIRE,.REPLY)
 Q 1
 ;
WAITREADY(PORT,TICKS) ; wait for background listener READY flag (0.05s ticks)
 N I
 S TICKS=+$G(TICKS) I 'TICKS S TICKS=100
 F I=1:1:TICKS Q:$D(^SUN7("MLLP",PORT,"READY"))  H 0.05
 Q $D(^SUN7("MLLP",PORT,"READY"))>0
