SUN7ADT ; śūnyatā7 non-dual adt engine and interbeing census
 ; pure mumps, persists beings in ^SUN7("BEING",mrn,...)
 ;
 Q
 ;
HANDLE(LINES,ACKOUT) ; process an HL7 ADT message and build ACKOUT(1..n)
 N MSG,TYPE,EVT,CTRL,SENDAPP,SENDFAC,DELIM
 D PARSE^SUN7PARSE(.LINES,.MSG)
 K ACKOUT
 I '$G(MSG("COUNT")) D BUILDACK(.ACKOUT,"AE","","no segments arrived","MSH^1^1","100^segment sequence error") Q
 I $G(MSG("SEG",1))'="MSH" D BUILDACK(.ACKOUT,"AE","","message must begin with MSH","MSH^1^1","100^segment sequence error") Q
 ;
 M DELIM=MSG("DELIM")
 S SENDAPP=$$FIELD^SUN7PARSE(.MSG,"MSH",3)
 S SENDFAC=$$FIELD^SUN7PARSE(.MSG,"MSH",4)
 S TYPE=$$FIELD^SUN7PARSE(.MSG,"MSH",9,1)
 S EVT=$$FIELD^SUN7PARSE(.MSG,"MSH",9,2)
 S CTRL=$$FIELD^SUN7PARSE(.MSG,"MSH",10)
 ;
 I TYPE="QRY" D DOQRY(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I TYPE'="ADT" D BUILDACK(.ACKOUT,"AR",CTRL,"mu: only ADT and QRY enter this census","MSH^1^9","200^unsupported message type",SENDAPP,SENDFAC,.DELIM) Q
 ;
 I EVT="A01" D DOA01(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A03" D DOA03(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A08" D DOA08(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A11" D DOA11(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A17" D DOA17(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A21" D DOA21(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A22" D DOA22(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A24" D DOA24(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A37" D DOA37(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 I EVT="A40" D DOA40(.MSG,.ACKOUT,CTRL,SENDAPP,SENDFAC,.DELIM) Q
 ;
 D BUILDACK(.ACKOUT,"AR",CTRL,"mu: event "_EVT_" rests outside this census","MSH^1^9","201^unsupported event code",SENDAPP,SENDFAC,.DELIM)
 Q
 ;
DOA01(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A01 admit (arising into the census)
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 S ^SUN7("BEING",MRN,"STATUS")="ACTIVE"
 D APPLY(.MSG,MRN,1)
 D LOGEVT(MRN,"A01","arose in census")
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted with equanimity: being "_MRN_" arose","","",SAPP,SFAC,.D)
 Q
 ;
DOA03(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A03 discharge (stepping out of the census)
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 I '$D(^SUN7("BEING",MRN)) D BUILDACK(.ACKOUT,"AE",CTRL,"being "_MRN_" unarisen","PID^1^3","204^unknown key identifier",SAPP,SFAC,.D) Q
 S ^SUN7("BEING",MRN,"STATUS")="LIBERATED"
 K ^SUN7("BEING",MRN,"LOC")
 D ADDNOTES(.MSG,MRN)
 D LOGEVT(MRN,"A03","stepped out of census")
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: being "_MRN_" stepped out","","",SAPP,SFAC,.D)
 Q
 ;
DOA08(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A08 update (impermanence; honors openness vs release)
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 I '$D(^SUN7("BEING",MRN)) D BUILDACK(.ACKOUT,"AE",CTRL,"being "_MRN_" unarisen","PID^1^3","204^unknown key identifier",SAPP,SFAC,.D) Q
 D APPLY(.MSG,MRN,1)
 D LOGEVT(MRN,"A08","shifted form")
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: impermanence applied to "_MRN,"","",SAPP,SFAC,.D)
 Q
 ;
DOA11(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A11 cancel admit (non-arising)
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 K ^SUN7("BEING",MRN)
 S ^SUN7("UNARISEN",MRN)=$$NOW^SUN7EMIT()
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: admit cancelled, being "_MRN_" never arose","","",SAPP,SFAC,.D)
 Q
 ;
DOA17(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A17 swap patients (two beds exchange stories)
 N MRN1,MRN2,LOC1,LOC2
 S MRN1=$$PIDMRN(.MSG,1)
 S MRN2=$$PIDMRN(.MSG,2)
 I (MRN1="")!(MRN2="") D BUILDACK(.ACKOUT,"AE",CTRL,"swap requires two PID segments","PID^2^3","101^required field missing",SAPP,SFAC,.D) Q
 I ('$D(^SUN7("BEING",MRN1)))!('$D(^SUN7("BEING",MRN2))) D BUILDACK(.ACKOUT,"AE",CTRL,"both beings must exist before swap","PID^1^3","204^unknown key identifier",SAPP,SFAC,.D) Q
 I MRN1=MRN2 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_MRN1_" swapped with itself","","",SAPP,SFAC,.D) Q
 TSTART ():SERIAL
 S LOC1=$G(^SUN7("BEING",MRN1,"LOC"))
 S LOC2=$G(^SUN7("BEING",MRN2,"LOC"))
 I LOC2'="" S ^SUN7("BEING",MRN1,"LOC")=LOC2
 E  K ^SUN7("BEING",MRN1,"LOC")
 I LOC1'="" S ^SUN7("BEING",MRN2,"LOC")=LOC1
 E  K ^SUN7("BEING",MRN2,"LOC")
 TCOMMIT
 D LOGEVT(MRN1,"A17","swapped bed with "_MRN2)
 D LOGEVT(MRN2,"A17","swapped bed with "_MRN1)
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_MRN1_" and "_MRN2_" traded places","","",SAPP,SFAC,.D)
 Q
 ;
DOA21(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A21 leave of absence (bardo state)
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 I '$D(^SUN7("BEING",MRN)) D BUILDACK(.ACKOUT,"AE",CTRL,"being "_MRN_" unarisen","PID^1^3","204^unknown key identifier",SAPP,SFAC,.D) Q
 S ^SUN7("BEING",MRN,"STATUS")="BARDO"
 D ADDNOTES(.MSG,MRN)
 D LOGEVT(MRN,"A21","entered bardo (bed held)")
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: being "_MRN_" in bardo, bed still held","","",SAPP,SFAC,.D)
 Q
 ;
DOA22(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A22 return from leave of absence
 N MRN
 S MRN=$$PIDMRN(.MSG,1)
 I MRN="" D BUILDACK(.ACKOUT,"AE",CTRL,"attachment error: PID-3 mrn required","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 I '$D(^SUN7("BEING",MRN)) D BUILDACK(.ACKOUT,"AE",CTRL,"being "_MRN_" unarisen","PID^1^3","204^unknown key identifier",SAPP,SFAC,.D) Q
 S ^SUN7("BEING",MRN,"STATUS")="ACTIVE"
 D ADDNOTES(.MSG,MRN)
 D LOGEVT(MRN,"A22","returned from bardo")
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: being "_MRN_" returned","","",SAPP,SFAC,.D)
 Q
 ;
DOA24(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A24 link patients (explicit interbeing)
 N MRN1,MRN2
 S MRN1=$$PIDMRN(.MSG,1)
 S MRN2=$$PIDMRN(.MSG,2)
 I (MRN1="")!(MRN2="") D BUILDACK(.ACKOUT,"AE",CTRL,"link requires two PID segments","PID^2^3","101^required field missing",SAPP,SFAC,.D) Q
 I MRN1=MRN2 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_MRN1_" already interbeing with itself","","",SAPP,SFAC,.D) Q
 S ^SUN7("BEING",MRN1,"LINK",MRN2)=1
 S ^SUN7("BEING",MRN2,"LINK",MRN1)=1
 D LOGEVT(MRN1,"A24","linked with "_MRN2)
 D LOGEVT(MRN2,"A24","linked with "_MRN1)
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_MRN1_" and "_MRN2_" interlinked","","",SAPP,SFAC,.D)
 Q
 ;
DOA37(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A37 unlink patients
 N MRN1,MRN2
 S MRN1=$$PIDMRN(.MSG,1)
 S MRN2=$$PIDMRN(.MSG,2)
 I (MRN1="")!(MRN2="") D BUILDACK(.ACKOUT,"AE",CTRL,"unlink requires two PID segments","PID^2^3","101^required field missing",SAPP,SFAC,.D) Q
 K ^SUN7("BEING",MRN1,"LINK",MRN2)
 K ^SUN7("BEING",MRN2,"LINK",MRN1)
 D LOGEVT(MRN1,"A37","unlinked from "_MRN2)
 D LOGEVT(MRN2,"A37","unlinked from "_MRN1)
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_MRN1_" and "_MRN2_" unlinked","","",SAPP,SFAC,.D)
 Q
 ;
DOA40(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; A40 merge patient identifiers (non-dual collapse)
 N SURV,PRIOR
 S SURV=$$RESOLVE($$PIDMRN(.MSG,1))
 S PRIOR=$$RESOLVE($$FIELD^SUN7PARSE(.MSG,"MRG",1,1))
 I SURV="" D BUILDACK(.ACKOUT,"AE",CTRL,"merge requires surviving PID-3","PID^1^3","101^required field missing",SAPP,SFAC,.D) Q
 I PRIOR="" D BUILDACK(.ACKOUT,"AE",CTRL,"merge requires prior MRG-1","MRG^1^1","101^required field missing",SAPP,SFAC,.D) Q
 I SURV=PRIOR D BUILDACK(.ACKOUT,"AA",CTRL,"already one: "_SURV,"","",SAPP,SFAC,.D) Q
 D MERGEONE(PRIOR,SURV)
 D ADDNOTES(.MSG,SURV)
 D BUILDACK(.ACKOUT,"AA",CTRL,"accepted: "_PRIOR_" and "_SURV_" were never two","","",SAPP,SFAC,.D)
 Q
 ;
RESOLVE(MRN) ; follow transitive A40 merge chains with cycle guard
 N CUR,STEPS
 S CUR=MRN,STEPS=0
 I CUR="" Q ""
 F  Q:'$D(^SUN7("MERGED",CUR))  Q:STEPS>32  S CUR=^SUN7("MERGED",CUR),STEPS=STEPS+1
 Q CUR
 ;
DOQRY(MSG,ACKOUT,CTRL,SAPP,SFAC,D) ; deprecated QRY^A19 / QRD / QRF query handler
 N F,C,D2,MRN,RM,NAME,DOB,SEX,ADDR,ST,LOC,QSI
 K ACKOUT
 I $D(D) M D2=D
 D FILLDELIM^SUN7EMIT(.D2)
 S F=D2("F"),C=D2("C")
 S MRN=$$FIELD^SUN7PARSE(.MSG,"QRD",8,1)
 I MRN="" S MRN=$$FIELD^SUN7PARSE(.MSG,"QRF",1,1)
 S RM=$$RESOLVE(MRN)
 S ACKOUT(1)=$$MSH^SUN7EMIT("śūnyatā7","OPENNESS",$G(SAPP,"SANGHA"),$G(SFAC,"NOW"),"ADR"_C_"A19","",.D2)
 I (RM="")!('$D(^SUN7("BEING",RM))) D  Q
 . S ACKOUT(2)="MSA"_F_"AR"_F_$G(CTRL)_F_"QRD deprecated since 2000; being "_$S(MRN="":"unspecified",1:MRN)_" unarisen"
 . S ACKOUT=2
 S ACKOUT(2)="MSA"_F_"AR"_F_$G(CTRL)_F_"QRD deprecated since 2000"
 S QSI=$$FINDSEG(.MSG,"QRD",1)
 S ACKOUT(3)=$S(QSI:$G(MSG("SEG",QSI,"RAW")),1:"QRD"_F_$$NOW^SUN7EMIT()_F_"R"_F_"I"_F_$G(CTRL)_F_F_F_"1"_C_"RD"_F_RM)
 S NAME=$TR($G(^SUN7("BEING",RM,"NAME")),"^",C)
 S DOB=$G(^SUN7("BEING",RM,"DOB"))
 S SEX=$G(^SUN7("BEING",RM,"SEX"))
 S ADDR=$G(^SUN7("BEING",RM,"ADDR"))
 S ST=$G(^SUN7("BEING",RM,"STATUS"))
 S LOC=$TR($G(^SUN7("BEING",RM,"LOC")),"^",C)
 S ACKOUT(4)="PID"_F_"1"_F_F_RM_C_C_C_"śūnyatā7"_C_"MR"_F_F_NAME_F_F_DOB_F_SEX_F_F_F_ADDR
 S ACKOUT(5)="NTE"_F_"1"_F_"L"_F_"status="_ST_$S(LOC'="":"; loc="_LOC,1:"")_$S(RM'=MRN:"; resolved from "_MRN,1:"")
 S ACKOUT=5
 Q
 ;
MERGEONE(PRIOR,SURV) ; fold PRIOR being into SURV using mumps MERGE
 N K,NEXTN,I
 I (PRIOR="")!(SURV="")!(PRIOR=SURV) Q
 TSTART ():SERIAL
 ; preserve notes from PRIOR into SURV before folding
 S I=0
 F  S I=$O(^SUN7("BEING",PRIOR,"NOTE",I)) Q:'I  D
 . S NEXTN=$I(^SUN7("BEING",SURV,"NOTE"))
 . S ^SUN7("BEING",SURV,"NOTE",NEXTN)=^SUN7("BEING",PRIOR,"NOTE",I)
 ; preserve links
 S K=""
 F  S K=$O(^SUN7("BEING",PRIOR,"LINK",K)) Q:K=""  D
 . I K'=SURV S ^SUN7("BEING",SURV,"LINK",K)=1
 . K ^SUN7("BEING",K,"LINK",PRIOR)
 . I K'=SURV S ^SUN7("BEING",K,"LINK",SURV)=1
 ; fold any fields SURV lacks, then record prior alias
 S K=""
 F  S K=$O(^SUN7("BEING",PRIOR,K)) Q:K=""  D
 . Q:(K="NOTE")!(K="LINK")!(K="HIST")!(K="ALIAS")
 . I '$D(^SUN7("BEING",SURV,K)) M ^SUN7("BEING",SURV,K)=^SUN7("BEING",PRIOR,K)
 M ^SUN7("BEING",SURV,"ALIAS")=^SUN7("BEING",PRIOR,"ALIAS")
 S ^SUN7("BEING",SURV,"ALIAS",PRIOR)=1
 S ^SUN7("MERGED",PRIOR)=SURV
 K ^SUN7("BEING",PRIOR)
 TCOMMIT
 D LOGEVT(SURV,"A40","merged with "_PRIOR)
 Q
 ;
MERGEALL() ; collapse every being in the census into mrn 0
 N MRN,COUNT
 S COUNT=0,MRN=""
 F  S MRN=$O(^SUN7("BEING",MRN)) Q:MRN=""  D
 . Q:MRN="0"
 . D MERGEONE(MRN,"0")
 . S COUNT=COUNT+1
 I COUNT,'$D(^SUN7("BEING","0","STATUS")) S ^SUN7("BEING","0","STATUS")="NONDUAL"
 I COUNT S ^SUN7("BEING","0","NAME")="ONE"
 Q COUNT
 ;
APPLY(MSG,MRN,OCC) ; apply PID, PV1, NTE fields honoring threefold openness (A/O/R)
 N PIDI,PV1I,SI,NEXTN,NTETEXT
 S PIDI=$$FINDSEG(.MSG,"PID",OCC)
 I PIDI D
 . D APPLYFLD(.MSG,PIDI,5,MRN,"NAME")
 . D APPLYFLD(.MSG,PIDI,7,MRN,"DOB")
 . D APPLYFLD(.MSG,PIDI,8,MRN,"SEX")
 . D APPLYFLD(.MSG,PIDI,11,MRN,"ADDR")
 S PV1I=$$FINDSEG(.MSG,"PV1",OCC)
 I PV1I D
 . D APPLYFLD(.MSG,PV1I,2,MRN,"CLASS")
 . D APPLYFLD(.MSG,PV1I,3,MRN,"LOC")
 ; collect any NTE comments
 D ADDNOTES(.MSG,MRN)
 Q
 ;
ADDNOTES(MSG,MRN) ; append any NTE-3 comments onto being notes
 N SI,NEXTN,NTETEXT
 S SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . Q:$G(MSG("SEG",SI))'="NTE"
 . S NTETEXT=$G(MSG("SEG",SI,3))
 . Q:NTETEXT=""
 . S NEXTN=$I(^SUN7("BEING",MRN,"NOTE"))
 . S ^SUN7("BEING",MRN,"NOTE",NEXTN)=NTETEXT
 Q
 ;
APPLYFLD(MSG,SI,FNUM,MRN,KEY) ; A sets, O leaves untouched, R ("") releases via KILL
 N ST
 S ST=$G(MSG("SEG",SI,FNUM,"STATE"),"O")
 I ST="O" Q
 I ST="R" K ^SUN7("BEING",MRN,KEY) Q
 S ^SUN7("BEING",MRN,KEY)=$G(MSG("SEG",SI,FNUM))
 Q
 ;
PIDMRN(MSG,OCC) ; fetch PID-3.1 from the OCC-th PID segment
 N SI
 S SI=$$FINDSEG(.MSG,"PID",OCC)
 I 'SI Q ""
 Q $G(MSG("SEG",SI,3,"R",1,1))
 ;
FINDSEG(MSG,SEGNAME,OCC) ; locate index of OCC-th segment named SEGNAME
 N SI,SEEN
 S OCC=+$G(OCC) I 'OCC S OCC=1
 S SEEN=0,SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D  Q:SEEN=OCC
 . I $G(MSG("SEG",SI))=SEGNAME S SEEN=SEEN+1
 I SEEN=OCC Q SI
 Q 0
 ;
LOGEVT(MRN,EVT,NOTE) ; append event to being history
 N N
 S N=$I(^SUN7("BEING",MRN,"HIST"))
 S ^SUN7("BEING",MRN,"HIST",N)=EVT_"|"_NOTE
 Q
 ;
BUILDACK(OUT,CODE,CTRL,TEXT,ERRLOC,ERRCODE,RECVAPP,RECVFAC,D) ; construct HL7 v2 ACK
 N F,C,D2
 K OUT
 I $D(D) M D2=D
 D FILLDELIM^SUN7EMIT(.D2)
 S F=D2("F"),C=D2("C")
 S OUT(1)=$$MSH^SUN7EMIT("śūnyatā7","OPENNESS",$G(RECVAPP,"SANGHA"),$G(RECVFAC,"NOW"),"ACK","",.D2)
 S OUT(2)="MSA"_F_CODE_F_$G(CTRL)_F_$G(TEXT)
 S OUT=2
 I ($G(ERRLOC)'="")!($G(ERRCODE)'="") D
 . S OUT(3)="ERR"_F_F_$TR($G(ERRLOC),"^",C)_F_$TR($G(ERRCODE),"^",C)_F_"E"
 . S OUT=3
 Q
 ;
RESET ; release the entire census global
 K ^SUN7
 Q
 ;
CENSUS ; display live census and $DATA tetralemma states
 N MRN,K,N,LK,AL
 W "śūnyatā7 census",!
 W "  root ^SUN7(""BEING"") ",$$DESCR^SUN7PARSE($D(^SUN7("BEING"))),!
 S MRN=""
 F  S MRN=$O(^SUN7("BEING",MRN)) Q:MRN=""  D
 . W "  mrn ",MRN," ",$$DESCR^SUN7PARSE($D(^SUN7("BEING",MRN))),!
 . F K="STATUS","NAME","DOB","SEX","LOC","ADDR" D
 . . I $D(^SUN7("BEING",MRN,K)) W "    ",K,": ",^SUN7("BEING",MRN,K),!
 . I $D(^SUN7("BEING",MRN,"LINK")) D
 . . W "    interbeing links:"
 . . S LK="" F  S LK=$O(^SUN7("BEING",MRN,"LINK",LK)) Q:LK=""  W " ",LK
 . . W !
 . I $D(^SUN7("BEING",MRN,"ALIAS")) D
 . . W "    merged priors:"
 . . S AL="" F  S AL=$O(^SUN7("BEING",MRN,"ALIAS",AL)) Q:AL=""  W " ",AL
 . . W !
 . I $D(^SUN7("BEING",MRN,"NOTE")) D
 . . S N=0 F  S N=$O(^SUN7("BEING",MRN,"NOTE",N)) Q:'N  W "    note: ",^SUN7("BEING",MRN,"NOTE",N),!
 Q
