SUN7EMIT ; śūnyatā7 hl7 v2 serializer and interdependent re-delimiter
 ; pure mumps, emits standard CR-terminated or display-ready segments
 ;
 Q
 ;
EMIT(MSG,OUT,NEWD) ; serialize parsed MSG into OUT(1..n), optionally with NEWD delimiters
 N D,SI,SEG,COUNT,LINE
 K OUT
 I $D(NEWD) M D=NEWD
 E  M D=MSG("DELIM")
 D FILLDELIM(.D)
 S COUNT=0,SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . S SEG=MSG("SEG",SI)
 . S LINE=$$EMITSEG(.MSG,SI,SEG,.D)
 . S COUNT=COUNT+1
 . S OUT(COUNT)=LINE
 S OUT=COUNT
 Q
 ;
WIRE(MSG,NEWD) ; serialize MSG to a single CR-delimited HL7 v2 wire string
 N OUT,I,RES
 D EMIT(.MSG,.OUT,.NEWD)
 S RES=""
 F I=1:1:$G(OUT) S RES=RES_OUT(I)_$C(13)
 Q RES
 ;
FILLDELIM(D) ; supply defaults if any delimiter slot is absent
 I $G(D("F"))="" S D("F")="|"
 I $G(D("C"))="" S D("C")="^"
 I $G(D("R"))="" S D("R")="~"
 I $G(D("E"))="" S D("E")="\"
 I $G(D("S"))="" S D("S")="&"
 I '$D(D("T")) S D("T")=""
 Q
 ;
EMITSEG(MSG,SI,SEG,D) ; serialize one segment
 N LINE,MAXF,FI,FSEP,ENC
 S FSEP=D("F")
 S MAXF=+$G(MSG("SEG",SI,"MAXF"))
 I SEG="MSH" D  Q LINE
 . S ENC=D("C")_D("R")_D("E")_D("S")_$G(D("T"))
 . S LINE="MSH"_FSEP_ENC
 . F FI=3:1:MAXF S LINE=LINE_FSEP_$$EMITFLD(.MSG,SI,FI,.D)
 ;
 S LINE=SEG
 F FI=1:1:MAXF S LINE=LINE_FSEP_$$EMITFLD(.MSG,SI,FI,.D)
 Q LINE
 ;
EMITFLD(MSG,SI,FI,D) ; serialize one field from its structured tree
 N STATE,NR,RI,OUT,RSTR
 S STATE=$G(MSG("SEG",SI,FI,"STATE"),"O")
 I STATE="O" Q ""
 I STATE="R" Q """"""
 S NR=+$G(MSG("SEG",SI,FI,"REPS"))
 I 'NR Q $$ESC^SUN7PARSE($G(MSG("SEG",SI,FI)),.D)
 S OUT=""
 F RI=1:1:NR D
 . S RSTR=$$EMITREP(.MSG,SI,FI,RI,.D)
 . S OUT=OUT_$S(RI>1:D("R"),1:"")_RSTR
 Q OUT
 ;
EMITREP(MSG,SI,FI,RI,D) ; serialize one repetition
 N RSTATE,CI,MAXC,OUT,CSTR
 S RSTATE=$G(MSG("SEG",SI,FI,"R",RI,"STATE"),"A")
 I RSTATE="O" Q ""
 I RSTATE="R" Q """"""
 S MAXC=0,CI=0
 F  S CI=$O(MSG("SEG",SI,FI,"R",RI,CI)) Q:'CI  S MAXC=CI
 I 'MAXC Q $$ESC^SUN7PARSE($G(MSG("SEG",SI,FI,"R",RI)),.D)
 S OUT=""
 F CI=1:1:MAXC D
 . S CSTR=$$EMITCOMP(.MSG,SI,FI,RI,CI,.D)
 . S OUT=OUT_$S(CI>1:D("C"),1:"")_CSTR
 Q OUT
 ;
EMITCOMP(MSG,SI,FI,RI,CI,D) ; serialize one component
 N CSTATE,SUBI,MAXS,OUT,SVAL,SSTATE
 S CSTATE=$G(MSG("SEG",SI,FI,"R",RI,CI,"STATE"),"O")
 I CSTATE="O" Q ""
 I CSTATE="R" Q """"""
 S MAXS=0,SUBI=0
 F  S SUBI=$O(MSG("SEG",SI,FI,"R",RI,CI,SUBI)) Q:'SUBI  S MAXS=SUBI
 I 'MAXS Q $$ESC^SUN7PARSE($G(MSG("SEG",SI,FI,"R",RI,CI)),.D)
 S OUT=""
 F SUBI=1:1:MAXS D
 . S SSTATE=$G(MSG("SEG",SI,FI,"R",RI,CI,SUBI,"STATE"),"O")
 . I SSTATE="O" S SVAL=""
 . E  I SSTATE="R" S SVAL=""""""
 . E  S SVAL=$$ESC^SUN7PARSE($G(MSG("SEG",SI,FI,"R",RI,CI,SUBI)),.D)
 . S OUT=OUT_$S(SUBI>1:D("S"),1:"")_SVAL
 Q OUT
 ;
REDELIM(LINES,COMP,OUT) ; re-emit an HL7 message with a new component delimiter
 N MSG,D
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM(.D)
 I $L($G(COMP))=1,(COMP'=D("F")),(COMP'=D("R")),(COMP'=D("E")),(COMP'=D("S")) S D("C")=COMP
 D EMIT(.MSG,.OUT,.D)
 Q
 ;
MSH(SENDAPP,SENDFAC,RECVAPP,RECVFAC,MSGTYPE,CTRLID,D) ; build standard UTF-8 MSH line
 N F,C,ENC,TS
 D FILLDELIM(.D)
 S F=D("F"),C=D("C")
 S ENC=D("C")_D("R")_D("E")_D("S")_$G(D("T"))
 S TS=$$NOW()
 I $G(SENDAPP)="" S SENDAPP="śūnyatā7"
 I $G(SENDFAC)="" S SENDFAC="OPENNESS"
 I $G(RECVAPP)="" S RECVAPP="SANGHA"
 I $G(RECVFAC)="" S RECVFAC="NOW"
 I $G(CTRLID)="" S CTRLID=$$NEXTID()
 ; MSH-1..18, setting MSH-18 to UNICODE UTF-8
 Q "MSH"_F_ENC_F_SENDAPP_F_SENDFAC_F_RECVAPP_F_RECVFAC_F_TS_F_F_MSGTYPE_F_CTRLID_F_"P"_F_"2.5.1"_F_F_F_F_F_F_"UNICODE UTF-8"
 ;
NOW() ; current UTC-like HL7 timestamp YYYYMMDDHHMMSS using $HOROLOG
 N H,D,T,YR,MO,DA,HR,MN,SC,ZD
 S ZD=$ZDATE($H,"YYYYMMDD2460SS")
 Q ZD
 ;
NEXTID() ; monotonically increasing message control id
 Q $I(^SUN7("SEQ"))
