SUN7PARSE ; śūnyatā7 hl7 v2 parser, openness states, and tetralemma
 ; pure mumps, utf-8 aware, zero dependencies
 ;
 ; hl7 fields arrive in three states:
 ;   A = arisen (present with form)
 ;   O = open (silent, untouched, prior state rests as it is)
 ;   R = released (explicit "" in wire form, lets go of prior value)
 ;
 Q
 ;
PARSE(LINES,MSG) ; parse array LINES(1..n) of segment lines into MSG tree
 N I,LINE,SEG,DELIM,COUNT
 K MSG
 S COUNT=0
 S I=0
 F  S I=$O(LINES(I)) Q:'I  D
 . S LINE=$$STRIPCR(LINES(I))
 . Q:LINE=""
 . S COUNT=COUNT+1
 . I COUNT=1 D
 . . D INITDELIM(LINE,.DELIM)
 . . M MSG("DELIM")=DELIM
 . S SEG=$E(LINE,1,3)
 . S MSG("SEG",COUNT)=SEG
 . S MSG("SEG",COUNT,"RAW")=LINE
 . D PARSESEG(LINE,COUNT,SEG,.DELIM,.MSG)
 S MSG("COUNT")=COUNT
 I 'COUNT D
 . D INITDELIM("",.DELIM)
 . M MSG("DELIM")=DELIM
 Q
 ;
PARSEWIRE(RAW,MSG) ; parse single wire string delimited by CR ($C(13)) or LF ($C(10))
 N LINES,I,N,PART,CLEAN
 K LINES
 S CLEAN=$TR(RAW,$C(10),$C(13))
 S N=$L(CLEAN,$C(13))
 F I=1:1:N D
 . S PART=$P(CLEAN,$C(13),I)
 . Q:PART=""
 . S LINES(I)=PART
 D PARSE(.LINES,.MSG)
 Q
 ;
INITDELIM(LINE,D) ; read interdependent boundary markers from MSH-1 and MSH-2
 N ENC
 K D
 I $E(LINE,1,3)="MSH",$L(LINE)'<8 D
 . S D("F")=$E(LINE,4)
 . S ENC=$P(LINE,D("F"),2)
 . S D("C")=$S($L(ENC)'<1:$E(ENC,1),1:"^")
 . S D("R")=$S($L(ENC)'<2:$E(ENC,2),1:"~")
 . S D("E")=$S($L(ENC)'<3:$E(ENC,3),1:"\")
 . S D("S")=$S($L(ENC)'<4:$E(ENC,4),1:"&")
 . S D("T")=$S($L(ENC)'<5:$E(ENC,5),1:"")
 E  D
 . S D("F")="|"
 . S D("C")="^"
 . S D("R")="~"
 . S D("E")="\"
 . S D("S")="&"
 . S D("T")=""
 Q
 ;
PARSESEG(LINE,SI,SEG,D,MSG) ; parse one segment into fields, reps, components, subcomponents
 N FSEP,NF,PI,FNUM,RAWF,STATE
 S FSEP=D("F")
 S NF=$L(LINE,FSEP)
 I SEG="MSH" D  Q
 . ; in hl7 v2, MSH-1 is the field separator itself, MSH-2 is encoding chars
 . S MSG("SEG",SI,1)=FSEP
 . S MSG("SEG",SI,1,"STATE")="A"
 . S MSG("SEG",SI,2)=$P(LINE,FSEP,2)
 . S MSG("SEG",SI,2,"STATE")="A"
 . F PI=3:1:NF D
 . . S FNUM=PI
 . . S RAWF=$P(LINE,FSEP,PI)
 . . D PARSEFLD(RAWF,SI,FNUM,.D,.MSG)
 . S MSG("SEG",SI,"MAXF")=$S(NF>2:NF,1:2)
 ;
 ; all other segments: SEG-1 starts at piece 2
 F PI=2:1:NF D
 . S FNUM=PI-1
 . S RAWF=$P(LINE,FSEP,PI)
 . D PARSEFLD(RAWF,SI,FNUM,.D,.MSG)
 S MSG("SEG",SI,"MAXF")=$S(NF>1:NF-1,1:0)
 Q
 ;
PARSEFLD(RAWF,SI,FNUM,D,MSG) ; parse field with openness state and sub-structure
 N STATE,NR,RI,REPV,NC,CI,COMPV,NS,SUBI,SUBV,UNESC
 S STATE=$$STATE(RAWF)
 S MSG("SEG",SI,FNUM,"STATE")=STATE
 I STATE="O" Q
 I STATE="R" S MSG("SEG",SI,FNUM)="""""" Q
 ;
 ; arisen field: decode top value and descend into reps/components/subcomponents
 S MSG("SEG",SI,FNUM)=$$UNESC(RAWF,.D)
 S NR=$L(RAWF,D("R"))
 S MSG("SEG",SI,FNUM,"REPS")=NR
 F RI=1:1:NR D
 . S REPV=$P(RAWF,D("R"),RI)
 . S MSG("SEG",SI,FNUM,"R",RI)=$$UNESC(REPV,.D)
 . S MSG("SEG",SI,FNUM,"R",RI,"STATE")=$$STATE(REPV)
 . S NC=$L(REPV,D("C"))
 . F CI=1:1:NC D
 . . S COMPV=$P(REPV,D("C"),CI)
 . . S MSG("SEG",SI,FNUM,"R",RI,CI)=$$UNESC(COMPV,.D)
 . . S MSG("SEG",SI,FNUM,"R",RI,CI,"STATE")=$$STATE(COMPV)
 . . S NS=$L(COMPV,D("S"))
 . . I NS>1 D
 . . . F SUBI=1:1:NS D
 . . . . S SUBV=$P(COMPV,D("S"),SUBI)
 . . . . S MSG("SEG",SI,FNUM,"R",RI,CI,SUBI)=$$UNESC(SUBV,.D)
 . . . . S MSG("SEG",SI,FNUM,"R",RI,CI,SUBI,"STATE")=$$STATE(SUBV)
 Q
 ;
STATE(VAL) ; classify wire value: O (open/silent), R (released via ""), A (arisen)
 I VAL="" Q "O"
 I VAL="""""" Q "R"
 Q "A"
 ;
FIELD(MSG,SEGNAME,FNUM,COMP,REP) ; fetch field or component from first matching segment
 N SI,FOUND
 S COMP=+$G(COMP),REP=+$G(REP) I 'REP S REP=1
 S FOUND=0,SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI!FOUND  D
 . I $G(MSG("SEG",SI))=SEGNAME S FOUND=SI
 I 'FOUND Q ""
 I 'COMP Q $G(MSG("SEG",FOUND,FNUM))
 Q $G(MSG("SEG",FOUND,FNUM,"R",REP,COMP))
 ;
FSTATE(MSG,SEGNAME,FNUM) ; fetch openness state (A, O, or R) of first matching segment field
 N SI,FOUND
 S FOUND=0,SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI!FOUND  D
 . I $G(MSG("SEG",SI))=SEGNAME S FOUND=SI
 I 'FOUND Q "O"
 Q $G(MSG("SEG",FOUND,FNUM,"STATE"),"O")
 ;
UNESC(S,D) ; unescape hl7 escape sequences (\F\, \S\, \R\, \E\, \T\, \.br\, \Xhh\)
 N E,OUT,I,LEN,CH,END,TOK
 S E=$G(D("E"),"\")
 I (E="")!(S'[E) Q S
 S OUT="",I=1,LEN=$L(S)
 F  Q:I>LEN  D
 . S CH=$E(S,I)
 . I CH'=E S OUT=OUT_CH,I=I+1 Q
 . S END=$F(S,E,I+1)
 . I 'END S OUT=OUT_CH,I=I+1 Q
 . S TOK=$E(S,I+1,END-2)
 . I TOK="F" S OUT=OUT_D("F")
 . E  I TOK="S" S OUT=OUT_D("C")
 . E  I TOK="R" S OUT=OUT_D("R")
 . E  I TOK="E" S OUT=OUT_E
 . E  I TOK="T" S OUT=OUT_D("S")
 . E  I TOK=".br" S OUT=OUT_$C(10)
 . E  I $E(TOK,1)="X",$$ISHEX($E(TOK,2,$L(TOK))) S OUT=OUT_$$HEXDEC($E(TOK,2,$L(TOK)))
 . E  S OUT=OUT_E_TOK_E
 . S I=END
 Q OUT
 ;
ESC(S,D) ; escape hl7 delimiters so form travels without breaking boundaries
 N E,OUT,I,LEN,CH
 S E=$G(D("E"),"\")
 I E="" Q S
 S OUT="",LEN=$L(S)
 F I=1:1:LEN D
 . S CH=$E(S,I)
 . I CH=E S OUT=OUT_E_"E"_E
 . E  I CH=D("F") S OUT=OUT_E_"F"_E
 . E  I CH=D("C") S OUT=OUT_E_"S"_E
 . E  I CH=D("R") S OUT=OUT_E_"R"_E
 . E  I CH=D("S") S OUT=OUT_E_"T"_E
 . E  I CH=$C(10) S OUT=OUT_E_".br"_E
 . E  S OUT=OUT_CH
 Q OUT
 ;
HEXDEC(HEX) ; decode hex pairs like 0A into bytes
 N OUT,I,PAIR
 S OUT=""
 F I=1:2:$L(HEX) D
 . S PAIR=$E(HEX,I,I+1)
 . Q:$L(PAIR)<2
 . S OUT=OUT_$C($$H2D(PAIR))
 Q OUT
 ;
ISHEX(HEX) ; true if HEX is non-blank, even-length, and strictly hexadecimal
 N I,CH,OK
 I (HEX="")!(($L(HEX)#2)'=0) Q 0
 S OK=1
 F I=1:1:$L(HEX) S CH=$E(HEX,I) I "0123456789ABCDEFabcdef"'[CH S OK=0 Q
 Q OK
 ;
H2D(H) ; two hex digits to decimal
 N U,D1,D2,DIG
 S DIG="0123456789ABCDEF"
 S U=$TR(H,"abcdef","ABCDEF")
 S D1=$F(DIG,$E(U,1))-2
 S D2=$F(DIG,$E(U,2))-2
 I (D1<0)!(D2<0) Q 0
 Q (D1*16)+D2
 ;
STRIPCR(S) ; remove trailing CR and LF
 F  Q:S=""  Q:($E(S,$L(S))'=$C(13))&($E(S,$L(S))'=$C(10))  S S=$E(S,1,$L(S)-1)
 Q S
 ;
TETRA(VAL) ; map mumps $DATA result to fourfold relational state (catuskoti)
 I VAL=0 Q "unarisen"
 I VAL=1 Q "leaf"
 I VAL=10 Q "interbeing"
 I VAL=11 Q "woven"
 Q "unknown"
 ;
DESCR(DVAL) ; format "$D=<code> (<label>)" for any $DATA value
 Q "$D="_DVAL_" ("_$$TETRA(DVAL)_")"
