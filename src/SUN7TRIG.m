SUN7TRIG ; śūnyatā7 $ZTRIGGER automatic karma on ^SUN7("BEING",*,*)
 ; pratityasamutpada at the database engine layer
 ;
 Q
 ;
INSTALL(QUIET) ; register SET and KILL triggers on ^SUN7("BEING",*,*)
 N OK1,OK2,OLDIO
 S QUIET=+$G(QUIET)
 S OLDIO=$IO
 I QUIET O "/dev/null" U "/dev/null"
 S OK1=$ZTRIGGER("ITEM","+^SUN7(""BEING"",*,*) -commands=S -name=SUN7KARMASET -xecute=""D ONSET^SUN7TRIG""")
 S OK2=$ZTRIGGER("ITEM","+^SUN7(""BEING"",*,*) -commands=K,ZK -name=SUN7KARMAKILL -xecute=""D ONKILL^SUN7TRIG""")
 I QUIET C "/dev/null" U OLDIO
 Q (OK1&OK2)
 ;
REMOVE(QUIET) ; remove all SUN7KARMA* triggers cleanly
 N OK,OLDIO
 S QUIET=+$G(QUIET)
 S OLDIO=$IO
 I QUIET O "/dev/null" U "/dev/null"
 S OK=$ZTRIGGER("ITEM","-SUN7KARMA*")
 I QUIET C "/dev/null" U OLDIO
 Q OK
 ;
STATUS ; display active triggers on ^SUN7
 N OK
 W "śūnyatā7 triggers on ^SUN7:",!
 S OK=$ZTRIGGER("SELECT","^SUN7")
 Q
 ;
ONSET ; transactional trigger callback on SET ^SUN7("BEING",mrn,key)
 N MRN,KEY,VAL,OLD
 S MRN=$QS($REFERENCE,2)
 S KEY=$QS($REFERENCE,3)
 Q:$$SKIPKEY(KEY)
 S VAL=$ZTVALUE
 S OLD=$ZTOLDVAL
 D EMITAUTO(MRN,KEY,"A",VAL,OLD)
 Q
 ;
ONKILL ; transactional trigger callback on KILL/ZKILL ^SUN7("BEING",mrn,key)
 N MRN,KEY,OLD
 S MRN=$QS($REFERENCE,2)
 S KEY=$QS($REFERENCE,3)
 Q:$$SKIPKEY(KEY)
 S OLD=$ZTOLDVAL
 D EMITAUTO(MRN,KEY,"R","",OLD)
 Q
 ;
SKIPKEY(KEY) ; skip internal bookkeeping subscripts
 I (KEY="")!(KEY="HIST")!(KEY="NOTE")!(KEY="ALIAS")!(KEY="LINK") Q 1
 Q 0
 ;
EMITAUTO(MRN,KEY,STATE,VAL,OLD) ; write auto-arisen ADT^A08 + ZMT metta into ^SUN7("OUTBOX",seq)
 N D,F,SEQ,PID,PV1,NTE,ZMT,MSH,WVAL
 D FILLDELIM^SUN7EMIT(.D)
 S F=D("F")
 S SEQ=$I(^SUN7("OUTBOX","SEQ"))
 S MSH=$$MSH^SUN7EMIT("śūnyatā7","TRIGGER","SANGHA","OUTBOX","ADT^A08","TRG"_SEQ,.D)
 S WVAL=$S(STATE="R":"""""",1:$$ESC^SUN7PARSE(VAL,.D))
 ;
 S PID="PID|1||"_MRN_"^^^śūnyatā7^MR"
 S PV1=""
 I KEY="NAME" S PID="PID|1||"_MRN_"^^^śūnyatā7^MR||"_$S(STATE="R":"""""",1:VAL)
 E  I KEY="DOB" S PID="PID|1||"_MRN_"^^^śūnyatā7^MR||||"_WVAL
 E  I KEY="SEX" S PID="PID|1||"_MRN_"^^^śūnyatā7^MR|||||"_WVAL
 E  I KEY="ADDR" S PID="PID|1||"_MRN_"^^^śūnyatā7^MR||||||||"_WVAL
 E  I KEY="LOC" S PV1="PV1|1|I|"_$S(STATE="R":"""""",1:VAL)
 E  I KEY="CLASS" S PV1="PV1|1|"_WVAL
 ;
 S NTE="NTE|1|L|trigger="_$ZTRIGGEROP_"; key="_KEY_"; old="_$$ESC^SUN7PARSE(OLD,.D)
 S ZMT="ZMT|1|"_MRN_"|may being "_MRN_" be at ease"
 ;
 S ^SUN7("OUTBOX",SEQ,1)=MSH
 S ^SUN7("OUTBOX",SEQ,2)=PID
 I PV1'="" D
 . S ^SUN7("OUTBOX",SEQ,3)=PV1
 . S ^SUN7("OUTBOX",SEQ,4)=NTE
 . S ^SUN7("OUTBOX",SEQ,5)=ZMT
 . S ^SUN7("OUTBOX",SEQ)=5
 E  D
 . S ^SUN7("OUTBOX",SEQ,3)=NTE
 . S ^SUN7("OUTBOX",SEQ,4)=ZMT
 . S ^SUN7("OUTBOX",SEQ)=4
 Q
 ;
OUTBOX ; print all trigger-emitted HL7 messages in ^SUN7("OUTBOX")
 N SEQ,I,CNT
 S CNT=0,SEQ=0
 F  S SEQ=$O(^SUN7("OUTBOX",SEQ)) Q:'SEQ  D
 . S CNT=CNT+1
 . W "--- outbox #",SEQ," ---",!
 . F I=1:1:$G(^SUN7("OUTBOX",SEQ)) W ^SUN7("OUTBOX",SEQ,I),!
 I 'CNT W "śūnyatā7 outbox: no messages arisen",!
 Q
 ;
DEMO ; install triggers, mutate ^SUN7 directly, show auto-emitted outbox, remove triggers
 N OK
 D RESET^SUN7ADT
 S OK=$$INSTALL(1)
 W "śūnyatā7 trig demo (installed=",OK,")",!
 S ^SUN7("BEING","108","NAME")="CLOUD^MORNING"
 S ^SUN7("BEING","108","LOC")="GARDEN^MAT-1"
 S ^SUN7("BEING","108","ADDR")="12 CEDAR PATH"
 K ^SUN7("BEING","108","ADDR")
 D OUTBOX
 S OK=$$REMOVE(1)
 W "triggers removed (ok=",OK,")",!
 Q
