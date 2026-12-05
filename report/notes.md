# Testing notes

## Environment
- Browser:  chrome (for website sessions; not needed for Postman tests)
- OS: window
- Device: postman desktop app,Laptop
- Date/time: 5 dec 2026 , around 11:30 to 14:00 IST
- API: https://restful-booker.herokuapp.com
- Website: https://automationintesting.online 

### Ways the API accepts credentials
1. Token: POST /auth with {"username","password"} in the JSON body returns {"token": "..."}. The token is sent as a "Cookie: token=<value>" header on PUT, PATCH and DELETE.
2. Basic Auth: an "Authorization: Basic <base64 of admin:password123>" header, with no token.
3. Reading a booking (GET) needs no credentials.

### Tests

| ID | Request | Expected | Actual | Evidence |
|----|---------|----------|--------|----------|
| AUTH-1 | PUT /booking/{id}, no credentials | 401 Unauthorized (missing credentials) | 403 Forbidden | AUTH-1-no-token.png |
| AUTH-2 | PUT /booking/{id}, Cookie: token=wrongtoken123 | 401 or 403 (invalid credentials) | 403 Forbidden | AUTH-2-wrong-token.png |
| AUTH-3 | PUT /booking/{id}, Basic Auth admin/password123, no token | 200 if the documentation lists Basic Auth | 200 OK, booking changed | AUTH-3-basic-auth.png, AUTH-3-readback.png |
| AUTH-4 | POST /auth, wrong password | 401 Unauthorized | 200 OK, body says "Bad credentials" | AUTH-4-bad-login.png |
| AUTH-5 | GET /booking/{id}, no credentials | 200 (public read) | 200 OK, booking returned | AUTH-5-public-read.png |
| AUTH-6 | POST /auth, valid Basic Auth header but wrong password in body | Credentials judged by the body: rejected | 200 OK, body says "Bad credentials" | AUTH-6-basic-on-auth.png |

### What happens when credentials are missing, wrong or on the wrong endpoint
- Missing (AUTH-1) and wrong (AUTH-2): both return 403, so a client cannot tell "not logged in" from "bad token".
- Wrong password at login (AUTH-4): returns 200 with an error message in the body, not an error status. A client that checks only the status code would treat a failed login as a success.
- Wrong endpoint (AUTH-6): /auth reads credentials only from the JSON body. A valid Basic Auth header sent to /auth is ignored.
- Public endpoint (AUTH-5): GET needs no login, so anyone who knows or guesses a booking ID can read the guest name and dates.
- Basic Auth (AUTH-3): the update endpoints accept the admin username and password directly, so the password alone is enough, with no token needed.

### How I checked each claim
I sent each request in Postman and recorded the status code and body. For AUTH-3 I read the booking back with GET to confirm the data really changed. Each request was run on a fresh booking, because the shared server resets and the chain's delete step removes bookings.

## Bugs found (add one line each as you find them)
- BUG-01: 
API validation bug): Checkout before check-in is accepted
Environment: Windows, Postman desktop, 5 Dec 2026, ~12:35 IST, restful-booker.herokuapp.com
Steps: POST /booking with checkin 2026-12-22 and checkout 2026-12-20, then GET /booking/1385
Actual: 200 OK on create, and GET returns the same reversed dates.
Expected: a 4xx error. A stay cannot end before it starts (basic booking logic; SQL audit A06 shows the same bad data).
Severity: Major. Priority: High. Reversed dates break availability and price calculation.
Evidence: API-checkout-before-checkin.png, API-checkout-before-checkin-readback.png
- BUG-02: 
(API validation bug): Negative total price is accepted
Steps: POST /booking with totalprice -500, then GET /booking/178
Actual: 200 OK on create, and GET returns totalprice -500.
Expected: a 4xx error. A price cannot be negative.
Severity: Major. Priority: High. It can corrupt revenue figures and refunds.
Evidence: API-negative-price.png, API-negative-price-readback.png
BUG-03 (API behaviour): Failed login returns 200 OK
Steps: POST /auth with username admin and password wrongpassword
Actual: 200 OK, body {"reason": "Bad credentials"}.
Expected: 401 Unauthorized. A failed login should not return a success status. (Expectation from standard HTTP semantics; to be compared with the documentation.)
Severity: Medium. Priority: Medium. Clients that check only the status code will treat a failed login as a success.
Evidence: AUTH-4-bad-login.png, AUTH-6-basic-on-auth.png
BUG-04 (API robustness): Missing firstname causes 500 Internal Server Error
Environment: Windows, Postman desktop, 5 Dec 2026, restful-booker.herokuapp.com
Steps: POST /booking with a valid body that has no "firstname" field
Actual: 500 Internal Server Error, repeated on every attempt.
Expected: 400 Bad Request with a message naming the missing field. Invalid input must not crash the server. (Source: HTTP standard; documentation says: fill in after Step 2)
Severity: Major. Priority: High. The client gets no useful error, and a server error hides a validation problem.
Evidence: API-500-missing-firstname.png
BUG-07 (Functional): Booking can be made for dates in the past
Environment: Windows, Chrome, automationintesting.online, 5 Dec 2026
Steps: 1) Open a room  2) Select 1 Dec 2026 to 3 Dec 2026 (today is 5 Dec 2026)  3) Enter guest details  4) Click Reserve Now
Actual: The booking is accepted and a confirmation is shown.
Expected: Past dates cannot be selected or reserved. (Source: common booking logic; a guest cannot stay in the past. Confirm with the product owner.)
Severity: Medium. Priority: Medium. It lets bad bookings reach the calendar and the owner's reports.

[report.pdf](https://github.com/user-attachments/files/35908696/report.pdf)

%PDF-1.4
%���� ReportLab Generated PDF document (opensource)
1 0 obj
<<
/F1 2 0 R /F2 3 0 R /F3 4 0 R
>>
endobj
2 0 obj
<<
/BaseFont /Helvetica /Encoding /WinAnsiEncoding /Name /F1 /Subtype /Type1 /Type /Font
>>
endobj
3 0 obj
<<
/BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding /Name /F2 /Subtype /Type1 /Type /Font
>>
endobj
4 0 obj
<<
/BaseFont /Courier /Encoding /WinAnsiEncoding /Name /F3 /Subtype /Type1 /Type /Font
>>
endobj
5 0 obj
<<
/Contents 16 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
6 0 obj
<<
/Contents 17 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
7 0 obj
<<
/Contents 18 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
8 0 obj
<<
/Contents 19 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
9 0 obj
<<
/Contents 20 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
10 0 obj
<<
/Contents 21 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
11 0 obj
<<
/Contents 22 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
12 0 obj
<<
/Contents 23 0 R /MediaBox [ 0 0 595.2756 841.8898 ] /Parent 15 0 R /Resources <<
/Font 1 0 R /ProcSet [ /PDF /Text /ImageB /ImageC /ImageI ]
>> /Rotate 0 /Trans <<

>> 
  /Type /Page
>>
endobj
13 0 obj
<<
/PageMode /UseNone /Pages 15 0 R /Type /Catalog
>>
endobj
14 0 obj
<<
/Author (Pushyami Bommareddy) /CreationDate (D:20261205113736+00'00') /Creator (\(unspecified\)) /Keywords () /ModDate (D:20261205113736+00'00') /Producer (ReportLab PDF Library - \(opensource\)) 
  /Subject (\(unspecified\)) /Title (QA Assessment Report) /Trapped /False
>>
endobj
15 0 obj
<<
/Count 8 /Kids [ 5 0 R 6 0 R 7 0 R 8 0 R 9 0 R 10 0 R 11 0 R 12 0 R ] /Type /Pages
>>
endobj
16 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 3044
>>
stream
Gatm=>Ar9+&q9;QR$WGJ(QP5j0.G0J8UB&2[+MbYU+^ec-/)6AM68K)#1t#I^*.&jcJ"<1Nf1oS89+&R+,:?ZpugkU@7G>pU!*0?3A+$<jS5$:P>Cggo'5D=AnJsp@r'FR[fY;%%ifol?-N*JVqF4P/DKh%0"E4Mo*7J9cD^L!R]ah3Q=VE7MS@5e.Or$&]=NqC7@);[atci8.!g88P92XWPmM?q3jQc[>Mb4I,cA!H$TN(V%i[-UK96mnJIdSlD)na4%)uhgi7oB9jc/e<pd>7S>c)K9*^\M\"4q*!3$:G/I2DL=BX^NJDD&BLC?B]GkIW+G2m@lkK9!ja@D<D\fXjoA.S^=B',eg#9%?%d,npf#hrXGTQa3:]hYTX*Yq5<MDeX,KK2.b!>>IIpa(b?hi%Ba):U>*mngK>_-*MK[Rf91nR%m9>Q&MjoTXQ\0b2!)1^*e3%<[FSO;5m!V4t&9a-/HRpb%..4<*<cV?OP5=AGLau,Sl=$Kc5oq&aHuuQ3iHpl:PW^8lVDC/45TH/X<6\1AJVuqfkQVF#C#IMlBSbZEU!Coh^90.o_q!?;*f0g4;6T6@Sh&$0I)AZQtE+C"3agYPYGX^Z9/&$iO-Wked$GCr`:91tCk9-s9AE;C3SZotiaV$,JVoR)C+JQoGT+;ALS7M4uKAl''jL+(D=/UoIs#1KY9i.3T'.#Tc9!9.qWQ3DOTH_*nVuPa@l3emE.eQX6iH#%h_QNUg_.q6Q@jr7f),Mr$%L8EQTK]bEX@(XlU/P%6@i8McW$L]H:rkAubWr0gW1`XA^;S5`o2qXNr-3qWAOLV"?^Vo8>6NUC2<IX50,%Xb*L;&r\:kE)OAK\#S_]EY.IMl)s3Z(`.[U86L=HsdE'm[3UTD:olfUVIq'k%HSjLB1Q<^`E<`OQ7rU<(?l._))p5TJ?]?1n+BSjeTJ0l0RcHD;e[Iok7_TnnZkJeo!XV9`;;#3/I6?.>tn13!%I=*<`9Ys&m,dk=VQ3?6UHd!EPi$s+d&6pV+Zc#=1V/;V?U`h[4H0anH*sPGZj-0UCZ"M5<a@0hp)lHIU?N.$>-ES%7NX--JKsAVIV1</L_p,bHB:ae]77i]/Blpb)SLUFL<O>:)nt#kCtn`M!6po`_A9kicRJhk\h"#-bn9V,BA/W)_^8U8k/#Zmlh+JdIqjWD=gf?:5$_Tl]g>r;<6;?]p5NAA>i_\^-r@=l_+gqaS,9"B`F';L8K^L;"FGXW@lmUg.RJELeBfL33Nh3M6cS7.u^7kCpu4a_AMk(V6+[V9W]B'N(/RlGG?JE@Uok*A-"7CLq02'f&`WA;V4Q@9DdWTubnC6leQJ]:@o2q#BB>2>$Z2:VXYnGQj>Hg18lQP@sPJV/L\.m`sHhO6uAXcC0/c"f(K"7dCB<gL`^3f9>X44,)(.6<AfbPTH;c-O>YgR$i-E1@o'a@J!'=[l0d_(iL-jWtaLbq4d3dL)nuP"?]&ei2mIh><<_qm[`<u1_&TARI8lFT\P4U<AWCDgnP_UR21UbIM7tmS-oYM%&nPX@&?NI1F]=B)"n4\j9PC:$\F2e+[?kpe]=XuU+%Ji/3J?t_$kU,Y"N4L.no24K*oAX-3\N"cS8=DhFgLeX7Al9eYXPW&=IMfUra_ZC_Nk>\Z_nq@(H7tD<`KO;B7!9]iU(Ki;_D<>]V@I_)b>aJDi0m;LHGM+EJF,a])<#S*hg4]Eeb]LJD,W-?@WV3_H_YHQ8Cg"pZ4n^;hg_7f<;A'lp2(!K^(XYf31Rmb:dk'C]sekr)!>ijtlA3Nau`UUpYHW1=TS>N;d<7EtTLkQjsKF<-SfHo3OVhq3L=H?@$en)rh/fc>iQ'6rWI;!mGcfT]"5`(:@-0`7B:)?XiM%tdHVk`_G;+L;Q"Ek:]W`rT;iSo`T[c2DEa'?24$\gV'+'I\%T>L_+Y#rQbU,8"7pkn`#r2sN?ugisaYC)=P$)2iu,JH3<0aph[aL.p(u-f-$r+#k6.rii`_5<377.#Pj'LFgIb^VD;AEJGncT<F>j5G3X4Ts*CErLpg9qn"`lN;[hkruOB[<f_%aH'mGSRH3iZh*AbX=.M_JSN?p$&pKA_S:(s4K(s$:mVc+M&_a&@/#lXm85ne0S&XP<88WHc=5kHhIQD6k;i7;?QAAH"OBh$TqhCh5KB-":"_O!m7Qt_8<YeEF20[Y/FP\j:9]fI"+r-">-`Rr:htO8op\sjbHK*=cGd7M/k:Lqumb\D;lV:J5kGTB!,T>$Df2S#+T=<5;?sGg0U(Rb';1$GXZQ_/)kLCLsR&/#BDUH]H=6fC:?==7qEmgB\V`qYi\37<5IRY-)D8S%dIt"o3T<ZZ!o]Yk;[nUhI#N(A.I:'dmg%ZJ5(KI@5!kRhho`E[EF4flR`YFI#bdV:j_!@J6%ie>K>Fs-A$+H^HLa/9fN>p-p\Ps;r"h*]tc6H7]+j6TL)R/FpPW<qq&To%fEqIbe4mpe,j7AmND9q.E4h]=>_11=5LWdIV'n+;m,#+N]8$15A[kKAE:c2#AN%hjJjU&rF$XjtJZ96-cVt5-8%.b1,[CmCa72jaV#+4PP8lN1V)JE?NmGm\H.ti@.4CkZPb$/fn0K;3U65eKRW"_5j<J=&uUQZ[M1+=`6:0A:2322Y.**Lnh,:XD0@\p7u%"uuXR(]5!WPUK=)MH;C4)Y*g9t,56]3Z.9?JcUBDnZIlaDhh9fnqgZ7\1>Cdp\\1^7>N*j',"X4*I)IqS?%RU[HRdh4sA^*-[m8gR5@Vhm58KL>/i4:,cqRQ!j4'2OTkgk;Nmkn$Rd#MluFd?f2[d@'a<\gPJ!k07*<7mE,TfnI^0sa6R&iT@1fJCnJ,F8oRX@J>,M>X\5G5MtI-pqkis*L5ZJ"33bh0B6&@TFFeQ)jdOALH%qc',1!X1\.'C6a(#slrA,>&dsZ0;J78\lS_)PZDc(Z3K<GBSd'&%9!T/pqLs[C`o$0%))=u+c\H%oj1''5\BSCeF'j$&K.RfI`p8QQoH[Y4mO@:L:H'C#g:7'H$rVfH2K4E\0[fDj);XJ'l(nt+3#J<L6p&~>endstream
endobj
17 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 2847
>>
stream
Gb!#]>BAQ-&q9SYfLNOu1V?8CkWEs'VeOuO8K:rIqVi<IKI#+o_#g9@rVNo/O;-eK1*`VO-_As75nU`dmXBM6#;6"#k'*<tge?\EB+I*HVK;6]c4Hk&^b=0C^X)21#q\P?=Pn<lXqud5]_s>soEDFIqoEh`56u],-Vc?(L\U6VcG*Z&[8L8/S/3(bGU]GC9=V1TEm=.hDFC'Pacg7`!Rnekq@d_Up""s5D85Y5/NENra1n>/mIT@AMXbrXN.TFg27ABf/II%bU)/(UkstS>FCT4>?.95,T=j\2DHQuKAjSVX`<)99.(L*">7Wti&4O$^\J.'\bCu0ioeS]_7?o/q18Q.&ROd;L>f)F%b;-?^aj40hn!6%W:R(b&-.@C3JmNK=dj!&;**A=gc<eb.<+XlUP$r=(,^7DP:s(WW0Mc&$![q6)W(qD/81"Ch8i=frJHQhl-gU6>93*URl6EAPrWq/BX=SXJ@LG#@ak"II=%hECKN(7]MO8#o:Hm2A"3K^@!mE.d"fBbYO2,XTZG:1eKLNl-gZBs2&nS-sq;520&N)7#?Zhoj^Tps/QKG/I#WJKj'EoRD_9`h76SM=k\pB/S7fMYtEPk`o_f_fB\2,W`]M,QJ0eYCF$]2q;FCDhY;c0JfjH2K,4S,;.XQ.^M:^b4,+i:K41kAaRV$q05FPAeZI9tkc'Q%^:.+F-t?9oZNKpq&thC+>unW@G>#rk5(2o]e2eqGi8ro(0oSrq_#8I;1_j=1*9IX*M$+dj)Yd6\p@fBj`;5O8[(TWf*9%U'X^oBB.n%Rg$A<h,k5Y#;VZUI^[ff+'psAUIFQd)7^c:5/50+B)mH`(sQm9PpBm&b6`id?qT?#.0*U^+uHsEWiCNUE8F[ebW"!I]_g8R'nO^=I(<V+R-&tmuSHn9Yo3R-iPkI9qEt`#T?J33N*a3H`6s?&&#Bt?C?4&<]S3F-Pt\mF)@^a0.bB#/Bq)+VPou^GZ.W\-cRKn7YIBcK>\reM*MK5OHq@c1Dc_2l]j2CUYpFp#Q^WDOf1HE$;OIt2dXT?SNG]%r_+F`1N\+E"-]>=QSYLt-`)LtjQX;g11qIqatj-YEHF'aU:rOR]`(T2R'C[^Y0>qh92SQH?U%hDCt4%5r9<YKl]d@S1`O53FD#31lfmC/&>=_e)L4$l8n$"Uj@8@0P=au!8)Qc[58ouZX.ZYi!tQb#Y2V7(=Mp+pG*r<:'sa^XF,^;!D2Hk\)aK(XGUUjc-YVLein.G^-"naUO\b[#jLIIoQlhp*_'eg']fZ"<jG_.9plld?\>h<Dai$1*MU,8%q;*+oR!;,=jM;Yu@s&L"O5&&dq(@'S0uYs2!rCuiIeZ*aA+q[7T'oAHD+R.:'*mq4BG_9YrsRF/+eM',g!dpU+A?>Q<@V*MAV)3;B=>W$\LK=3Y[V/^,HS%QmQdsKSnq#e2["e<+0aEH4;LKS<,*aN%XMT"ZfAO#QI8`B>5Q!OYbO/S%<9=d'ffPl*c%jPB'ZW"UZn/?["4,t3Q,)%%)&EG07`r.7=$'0i*\MaE_`eELS0V2eBmi,<4@olkJPgPH+LtCU[g$3Rr'TMeWOb><)YJ-[;DD8l6joK\iD*Ma3+1l^L"M36h$T#GT?WKphFl</^C:S"Rgb#S?SdG>/CgH\bHK#4^^'8Oo$05llWdg#]@8n_#"ri]2?HY#iMp/JB.)">s%6b(@AQ>2"_@S/nm=9lEsp2'I*!unaH8QY;9f2cp)dPpYj^[B*bQHW6$u0%:*T8BU7HAK"H0[m6'$HAC$/Xl<ZMek.4]k1;(54Y+%j2bW8CAeL^JmG6+n9"]L_0jVYG0M^%Ht,\Q^o,GpNeTJ7WB[hm<c[saP6d+pcEl;:-Bq1kt\M=i^';8A3Lg14R5'=1BNc`3t$9mW+0)&"euQ475V/n8L#W]NJN2&@"Z"&Qj>d$Ios2BHM/)/2D88&dFTd7OP*^([OfqL9`&VdeIq1TM8u.t<.[#7`US6h;<SW?=(:Wk_Ag8s;Dj5f/&rZ9BM!@'j")5$alLRWl2/edNsJ5+m@i;jT>nmKnjZ#&Vn&%9utJ[J`-TSceXDXWZefcY6PMgn3c>:M]8_k]EE9C]f)AG,+1.lUBSEY7>_P/Rn_S?YT<6/%BI%%m@l#qMoNUlK2/@NpnukZ$Jf1j/I9;j/SPZBl)hZf$3pac2=BEP:M#^N1a\XMu`U&f8iZ4Y=";\(6q:/f)oDXeB(-4V5P0QB'</(=ZYhVo54C$#),65KVq5gT64'Ve"*Y4M8]N6O9.h_R9'i4)3`?:>g-o*N2e'2Z5<A3*nX4QE_NiTaoA%iG$8bHYRJWPPe<q:qbMD_=Wb$g;tkhhp]7TI[b?p%\isj*2Od?Qn8,@;lA^G)WM/Y@f$1[3C#Q;cHkA3k_."]^W4?h$6%ZP,oDuim"cSq'WM;`QhEdM*l1tGZ6Od3f#)sPY6b,,g>lmkh-U[sBBgg<<&rqg6/u7;*mqm*L4lW-b3antUOV8'uP68%EWi*PDkh-pT47jLt_/2?$Vjq?uj&2VjQdkKt)LQnFO55iUCi\.;/#2@Adc,sl.Ifi0RDTQS\N*>;dT_I'BIWe.g\\AG43?._B54/QSk=Cd7jROn;6?DImUVZ$%-u>p+ElZ]b`XD,TG1s;U?!2W[Qm?pp.,t'r)o[Eb`nG23A:O;[o85@M.XZZehC"bQ2D@O;k*$WAMA2<#'%YNbgnpRWb^2Ds+5(23FYM!mp[/^ko*JC*UWE!.daJm9N_Q=">/pFjD>;1jR-YR.4s+=/KYQj<KBGiBHh%Z1,-DToLB#T-T&$#:JkV@<LVsY-0P4V`KAaUr<F=P%Bn!L7t&`BJ<`ecQ<!'TKt-`689"8e-Piif~>endstream
endobj
18 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 3474
>>
stream
Gau0F=``=e&q9SYkc0%BSK_Lt,dari\md2[g58R*?MH8YL*URH?uUp1[e@ISpC&_U,S>]dCf6Q%bgAT0ht.3WFSt#-5Q*1Loc2ieCk,s2Hj,8,feEF3GOmbC]I??_1uN(cq-J,a_fH93r]=E7!i+Q,0f7^n>SG>LB%a>HX1'eZm0^#%N+^h0a#Q9Q?'=>(JVPH(*8!0&lX[V=.1_$J>F9nmq+jD_[HgNXg06bF2$^0:rAWeBc(C;,9O1kD/B>aDj01.jgC3+,=*&%J3jV>+U,X\boOtttn;q2VQGqc0;8iDq9OcX";38UP8NGiN*&8L)q&]ddo'@!`A0&["n5IVQ5/mU=N1nl-ib?H]4CjS#%X>qV\"CU>0\qbij,@*&DbsE,cNM4Wp')9;Y[kQQf/!.oCRtKJ$!=Ng">n"Q*7k;;7,@)`cn#]79OGk/M8TP7-tP.I1:c)B0]iD;U1AbB\iV\ee6=27;ppc5D@"#*&raQo-QYVh`nund-"=qR#ShSnBulSPcX<$6W!Cg@nf;A,OQ^DH,i?La%JR>u+S_b=PS?Rk>bQZ[JSUk#F^m,a7d-pW3NgaeHB6P)CE'tpp!mt#G\AP7*c^.>W47:4Kc@"-`M!E#TSP0h[VdbTQ:rg6N&5O0;?B5jreC=-+j4"pi'S+_W+A%1,$Me`<ZsttNeK$G@ZG,jbRZcF)akrIKq-YM4PXs*@XPAh0QgZVD2(HR#Y_pbi/Srg!JGI'YIYC.73(?jM\1FG"!7@;h9C_UqbNDT]Up=C,0I<!]O&8<!F")ps&RKQ[B<F=qRYN"[cU68rlu"AOO)Ip4YYdV4-U^'KRd04;0Mb%[4!tDJStjOQgjM?$X-pn!O*+)7tFj))/=tL7N0o,WRAU9?TrrP)HWA#H![9P&QU&:,GWHG`Pi9pNaKqkIqb?p;;hOuq!`DiL52i*bm-Q!p?ptsr(]W99]YT0AYCc[bpAB"@e:j9_nUk40?[M[Q@aDAOTetMp=3Z3+\j:A7*%\]O1:R["]H4J0m\=.0/!IUN&aE*MsD9:m/WEP\Xr%'?sBM*f:\Qm\qaCVc!5>TJEAkhB+&Vn$_Mru"72G,j#Cg`cm)_beP@bE+rmO6J7^;*=V8*h0pl7,a4.35n'!WQL33P#!quWek]q":JrX[Wg&4d:d\A&r:Y56,lOG%WpZE#<6Z(@[cnIU]1G$]g5i^#5$Pja!PjW4FiD#)tU,6IPBqQ6C.8E(u!+4n2-:SM?&"nK?)W$`<l.pj+i4n;b2l?lf#*?<:"2;dVZkC(A0Sl/$5:>\N%.J@%J7227"%-"VFfTBm-PL4,G-uHrGG2u0LS;]RJJPp4mTl`:"YA)3W7+>YYtpR./cIS#Ws=.ZS=0G2!?Q!a#BU0tq(_*'04_'&M3+Dr:CS<OO?1`E)e`uHMbnt;HM3>C"ZpkN+@CZ?]m2I:3";\T\\iA%_Guep0WWl`0U_08Rg(9k)#4$p=9UQGArc0eRL3clT3:H,ZD99Pa98OdC"/+uGG()(:ZH6kM)ma?K=F;V8uD\HJF&>DZL4sW'O!a$.KemmCDJc*on?:QR/o-ss5PdoT,FWV#ur$7EMK_@)]BPRVbo:$"Jul#j.ZS(8\p>4Y#n/,Ni5EHV`2Zd1lu%mqT'Y]O80Y1+up<^a9`kbiT>fc)]C!4Vic&gD4%!a%87e)JUQ8e4g?CDRLVf!_5aB1M\U)]77hmioi5*UqtAmrLk]h:J1_(m#I5:@)8s<:,2uhaK^F0SoWi6Q=<%H4\+G>F4CROEj:u#,j"L2rgDb!Ed=:Z`pZ)-0RLT-`Z!^e&$fm3O^5-423Ma,jl`I.G8Ok]qSG&USDePMT-HsIZ]tI%A=%unWVY-B9Ta%&G)+DMfb,Zi><=_gl%1Jj3Qt_;$B[/;ET#;Jj:_,,ql))CNTMdr&1O_Ddd^._CU\`G+NoQW\l2<]f1/YcNpGW]W131,"RE*,r$01rKb2-1%'LaZ8\Uf%=r-/mN0r>Xt$s<W?r$\A(S^6:TaW]i0.WUK0jq\g,&N%"D(B+<WAbuM.&g6!hES4G&4ACt*/^H3;S2=[[%B.Srl]'F\KMPJu&<39T)hqu4'@u5/M5(0SdU_+87>fQKlSqHrPoX3K71I?:W]FJ>1SM.qLEo?gDA)^c-i9u^4H]Yd_5WRHW".\AP+VrqJdIm.K.8]U4[,'"/;s,M)7-V,gF,o_%jXY2R%dT>aC(l:Z/.<t,5A"2[J2!+4j8uhboKI)X8:uCZEn,ra"V7S-SbH@fu(L>%%raGbhjP)=L`b_Pl-B9LT7*NH^;bl0hS*RG?&LE7Ya;'T1HRB'0IoY1s23O;Qr\N>0Rl;=X[n(r9mN'W-Ad>Lq/Cj5og,`.,roLX^#n=("AWo*iS$2+H,J_UHsI[H.`n,8NugD0!_dPJpd/1;V3<l4KCC-dk3Gi=gLX]\FX[/p]WN<AKT5o[QAIE+c7T'Ybs0(dN358ZX_(Tg6Wh.[/6<]#L9&kF!J7d$hVKZipF8B;-g5C]6GnQ.m%%]&KOA@@6\FrY#L+4AssaL/^++;$QrJo#Rs8GJW*kaHG]lAN(g-O<o)XU>ci6CoiS3e2;;\upf151_<'qX^Yr;>VG_X:?\AnVli4Kc]K#-ta+Ilsm"(eBG70PRUHRG[C_N#PZg#QrHk2<CSk$r-cR78<9L#l/%U*e3=6Po-VUg9F_UE.XFKHX=pMSlgCkI153a,r#$ZoS*1WQF4\Vj><p$6A!.c$\tL0,J]KbXt?]VmJ.Nh[28?%;^8LueeH.E+A0cKaK#m:(29p&,"\,.0m&cajU`OE@ol?7C'I<QhP0eNWjk*j=cXFEQd)?!8GY.6g7h<1]BTagSee]m6u_5'7_>;%`</(qL('//R9oZH,lf4;3H0@g<Fc3'o<Q0Q0ufacBr!'_DC\W<u+mB'Q;r_3H-]25_2c*(8[I_C(?/^>S45L`>8I`4mV"ls;@a`9tPA"PK3-nc)!2>8PSHli1<(jS!hl^W+d6#Es20DJ]UM\I'Z9[VjP)B1tpjkWq9%3g/WnT8$#8E[[Wb:C\iamt$t7R@T[O@8m6+=;C?.TnU^-)-58"Ag+`<q416:(O$9P@"*j\.@OP]DWC<j,mlr4=TT-fqNWHI;id.k>+9eTEt"\@!V[HBDKF?jWe1*0:K@V@LF,:h,Ba)#;,sP9RPQM@Q$T,AlCjehZt<^5e%bQ3Uu1t\TuEY#!?l&0aZ_&Ap@t0(&0+j9I8EGc@5"%Ya;W%U3Y1l9%W@7&`9W^Rc''E9_0.6@r]3FRqXi@J@kpG*ZUOLDFWYP/5hh4J%tb^//3Y0YbUYOHr\J#=W[RGV;XntF@C]jDObj]P00\;=O0mprRZ_O\3?!V_=g8\'[Z#!kRDqHG;:pY`6:ud=@@ZF.<<U[@7H"oH=iM]7?PS^mQfp?KH4]D*9Z9t%'o7gD(25pCVP2?%6:`\<<,>iR`?Z:[Sgk`,f#qN^>:hR(<@O##g1:IfmNZ=,[la*AIq_@Q,l~>endstream
endobj
19 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 3561
>>
stream
Gau0G=``=W&q801ka*mE.>]3=;%fEkC)u'NGfK8&n*X/caot@uKJ=!kLDBjdD#c[U2ME;uPDU@e"T%oi-:u"k^I8'kqZ(!#nDPku@_m-mA7uB[H3%[-G<aqq.hf2G)PcYG__I!0,-^r+>)<\645D'7C"X^=XGL?r7ml)!6gs.SNoQMGZ-S")DV6@q&fAE,)R!MHcf%O\q_Vc?`QKDus+KW`6*POt`,P$4?IKXA@HI&!jLi!OS8g8)9ao'cL+"c/)oNrGa9BIJcHQY4[YnLOG=4,n/1>o@C&r=-%P18O!%B,@c4Sjf>X4edL0n]V?Y=nV'a@@B]M!-U)31F^:u@E]YpIM]PXV+]5_B5n!?68G@).5/4;uS"LB4PG%!VdB&+@CHFg6Mt2dj4/YRJtd,5*8CW*79.@7?gA&_mqRfeX!Y$:@%4/Pjs.0YM`K/:$=:SllmonR/11Gc"f)q]C-!Me-)_CWj(.?AD`=*tCNPN<LiF.Z&`K6!Z1-VaIa!bOZRAYOQ)6TUDA(#J1Ma4udTG=GjSHR.q9i_H+G##a,`3'[I;b!"X]YR'0W-"6K"I)?RWV,7b_/8HE6N%lX$OaI?lX[-nWrUbV?Uk+TO%G,RC7\GGsQm6g@$&8#`Re!T7pUMHrF$jS/jU(3.\Q8"a9>F=Cu2[qT5P1diCg;YR9.+!(PP9[:;bh$\1'VirZfL4]B@m3N!NSil6A;jd:`;hU#WdIM\dm\F,PE@_G^i1=;*D.[iE1;KM%OVB\nX9I_%0m#$mq[Y0UP^K\[>L?7PI4i_3k2<.*A#+R]jYBKk[Y%B;<AN8jI7@HW+shUdtu"cVEA;Lg\Bas9kkHKN:Fu\FJ<rpT:#?SFL1N4>e2a_97'm_O_KmhU=Dhp(cdb8Ef@uZRO2]%+r$]bnDnH'!r/)RN_Q5K>3k3E;l)XSHp(%!)>ZKN8J/#Mha^jH[cZO(KJ_U(@fsqqar*&jCea?so).YL/<fO"8_bF2Ji=UU2O@q&dX\M'JQi00-K9(NQhM:4&4UnmNh+XSYnhL'(q>m=K.mm/N\AbD()lBs,=Sb)"kf:L1ATT<E]I?;/QYk"Bcg*!4ZiJQa@$P%WJ*jd>E:On_.Sm2RrBC2%_142\Cup#RZ%'sq01>$WZ&\6O(.d5q3661i6*F)@[Oi:YUa3(8mdko6S6A@#_+1(.2'@&A.Z'ijp?OWOK8J4#NGJ5<++[n?pCp#b:=%$Sn>K((H3CM^tjRWGp'djU"i.^Jq$+A.6(LUFs)eGGSrt7/R0-6W<S/!-q`)kPp-Yme)&Fs@8R,8(h21R(-b:k^XgGTP;ikg_A#Xp2>.smHF=T8X[ukm@c9da7_Sc!g$Tp5CPk`0lik*SRj/>1fMWEGBU6YC,k;-ZmI@\DNhcP4gAA0YPDHM<*XET;[U:k]0m!l%WfdC+M\!Lq&[V@gcrqU%^"DPA,-_WpBS"^%Aqa3GH]:X-MH/O/d$'-9.R#AO4D5/-[aX(r`u;2M9,^O/I`]/s"B/=3/o9,Z]A5o3ICZ:_fM<P9Q$f%pX'3J\HdNGZLg`or*eI<d)r&s9^0]WeSU\8)hp;:`MKn1kjVlcPHV^2G5e8V&kX):9mEe0r_u5[3e\piD=4put4GL8JL`lf-L_7St=f4)o:U^\5<6-+s4(M965IOUZ6uu(0jLA,rS"iHCI4i.RG3Ru?>5[1Fjq1O%LF&6>LbrCHr;miM)F1cDTF,e<SS"h&p'I(Q)GkWL\DOPl&G'QqV,Vp1]$5]jB3V`8X%pmh>raS-ehgKRW:Y\<N1kup-O7=J&qABBXnKl(BM=qt0$-'l)HUOdY`1VCs$>5nUAoHkAZ8\nH(kIeqqN#C2FuKH"CfKH#+SuKTZSfS$I1:T#(BD(7QBTRb\8bD*X8!a`p1`^T;mafN2ljH?h/N2W-]Qs@Q*lB7MOL\'RSTi8kci2$HLI0TBV;]4F*(Z6l&pAd20>RfnSUJ'PqLE&;?#,J$(Ltm_m`1InhWa:X<ETNg)>b'H@F5/`_#>#-.rWj;k)*k\Ekt8=*k9Q\;)/<("ePW;AD#D`7QqMleV6[9DS8QBqDl@W`S9U'R[R4S?W<;e;eB'OnWi35i[G$9$Rh-`R1_)*u/D>(^q;,'98>bSRA=NiN@AM>1i)U'B?p*O<H"fSaiCY^%gSMHSDAL"_dO:>pc`5%Q:bTJ8eE=o>\Q;tiD^Cne<A:;_29U!>ebIhLIq=;&<gq&D`[DaMZNF,b``-QQbW/1Le]M7n]a[&(\,.lsq]DBBuXAnRo<,,C\RPp%=V<g<^.q\&.WAM>Nc[WE`\HdVdG`Md%`)*h7?W+0D0Ou!R:]BEk,g`'j33*0BUY,iQ7*h?_C<ACr($9Ak-)O!,.,orS_9c3I)NIYM49nh:o@<W-m=31p3517ueK.br-p#l`-;3DFmo3O4^EU"jc9='!Q_QCiQ]VDVRrg`XTL!s!V;oF&l%`1d"TpPUM;g$N^FO1lZF\0V$H0JNA!SekpLseg(<[pEhdpUQW@js"'[E+4M=F/q,p&D=d!C_<!kacIP//"nt]2/^VkX'R,VPh"Z#.Q`/!u_ideu.[E+'7#r$ZNoE5q:BR3?1NshrtC'#.QN0-R-bM>ppI41R;hp2Q$";S1n<F-1$fZo.gio9Yu3o7B!su&!50Oi8t>#FNF%l;n^b[kCoLk\P57?'<i62<s80m_<j!n?`#$>$tN/1qkQgBZ[`!`L#PjbP514e7n8a909U5A;]XFP2d"c]DbF`#f<N..YrRFpF'1BFS#H.R:0d3HEf[G%L_fc$O>DJ']?`mVcmd@('F-$<?NmG\pX2$>b,U"q[Z=/@[`2?\>hAQ9HoO4+dO.T>j4^s/(%!*&U!\=ImeZrMj>[#2k<!0iMa+HCqtAc+@gLiK!DgIX`)D'Ui(bnmeHN;Q[9:&EElf7*%:'p`Xt6S+MWM*I>JuTA&o+AVKHH*uX1lcWm#o\o<Ysj6q6E/'lc\RO@X5>e>CB@"gUk)bg?r8#G)`r<9A?Jo[WZ@h2;6V6D6$.\g8/Z:BTl`UUdgj?dO$j*A=#3Rd3cK48WEErko/Yh_KC:qWk1`CQY<qY*bJ8;Qt>f]1eZ#6Q(*^)i^:7o4(IBGEe"'3?bb:akMi1R1*$8]+8VS*/'JO`*Ju(D'[OLnSmq_@kd"hO=K89SN3IX*5`j;u7js:H.8N'L,cOaL=6RJ?dG8VQ>b?ZA+]]-?X,ni9j+SCC'a"`?%`Dn_B_RDuXbT7G16Mf6^$3`&2+B8gQ$$^4,lB1)c[odNKn5olas#AFS?*n]hXh)YU73b1@c9$dIHk=(/`'tLUdR<#LBD@Z&)`WgNfF=@4YV`4$N\Q"E"N=Z!:c-9LoJGH0Ge$DLq`P^Lmoc2Ck@W2)`k[EZ\u/RC#rYNng[-oIAq6<g\Pl0FalE"ke2I*K]>-oSj-gh'fu5<HhG)=a1pG:h-\'d5FTlO?]Y50Ieg*lqI^omo+TY9()_=NfKV/;k]5&!LV*HPLq]Pm<Li.qPK3NI8?u:?9P3eKebNdul3=E\P>O)mJ-^I?I!LV,BD8>g_*NPH6#gimj^7f+L"k_[Qd<(_51]4XGQ.i_e\SZ~>endstream
endobj
20 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 2862
>>
stream
Gb"/)>B?=E&q9SYkf:f2LELRSE1WT-PP&fg`JM:907M;&ndI5TKSpl&WUo"C97VQ_!+W8-m%2q@&k>Kk]0AmC?ah/Nit%:PH<YpofC8J9!CGcA(5SrXE;^*gYE-C>Ps(/kE&G7TY$!f*D$%>aPI5XdPd=R^e#?bSTT3WO[Y\p@@J8ds:=GH*l'@)BI-#@4A2&e^4P`-*XUjlqm?T&G[<d3&fAGN_-R#]OX/!5m.50ACK@Lh<"Z9BA(SqlTgXIdl1=>*u0VVAd[UtAaL`m1SqgkKDQ7uI.5KOgUTCXVZZP+cU+Ar]:_(po9r,<)Z]F@NbI"hUDr%1_%27g(A@f\,3?&*!_J]Hb$7iNU`Nrk%M#^5HO1TOi%:4S3lPu0@1b&*@C"%pLV3UP'1X_%?Xj)q9CG`rUUJ*LT*$hbF@oV]LA'c;HO#Q>&Pq&Tp(+cRW!E*29cc#Bo%.Ldtg..AW9etAO=M4^@=Lq/lBeK27ua;'L<U/DkbGuCf!<9bpb+hu&@C`2&MWEoaSYt?s]1s-JmTBth66hrEI>HYoI=N5:hT'H?t^Z3-Tb0O##a+dTY0*=$Un@^nK4;+53O7;(?)[IYhi\lfP*dWld`uk%LJ!lrI#]pdKR62#YmlB9r7H2/K4gj68FCCAb8Qr\qhN^@NcQ;gOq\c#a"lHAW+*G6hMne-8>P<EKJ\6DmS`VFeRn*#tcA<<llf7[p.\7Z"*,LBgNe9eLZ"t45MI&u#5VlYmYh3r.3g<r;-qd+)'61saR=.W#/VoC:kXdU,0/%8h;2CDA(O;K:QM?7f@f7%&_JL@<`Q$oZc'rT^D9[7'9>F#XXOkTUQL:K-NapOl"e'4(f9EEs'Ioi<"4JFGNJ$@]2"=,nrcD,1k/sM6?0Y4NX0:S&@*q;?o9C3tWYksI(`'J&@d!k%K]24>Von!oZNrTr_m,a%;?XE7s"8[kV\JFKRZ%cPV;ODR;4-oL&VfV/[4itbaFe@L%%rNmR0hE6:5j96jRF!5"-soI/oRBZ\K;<bd<GgI5@<A5/%t+cTaQ0BW`+7>ka^)][Q6`LeYs(_lZgZ&#+a)T@;KEIGTqi39K9)JaHE5mP[=.Fq=X7::KSgr`[hCiL\,:S.1[$%OS?M>SEluk9c-3Q2>/G,d.bG)(1:[5'Ar-4m:o9fOLDJCA>#&_@;b=bXSH46ao@#/VgDMC=8_s_86Zqj&+';pqXFiZqa2A/[WNjWm/X;"Vr$df>EAI>aMsUMWN9-e<DQ(gibA&i+\&_r`-\N3R$'L"Z.NN9C,?,3Y$ET2(n_d^^mD3cDdg`=T,mJ=.cAKh:MI(r)<NLD$,"U9\<B;bP7E@fe$PR6UGn,F6[sYH:6;$*4/j$/h=d3^T]9\"p9UD>Y1f3(?ue1l^i+\3l>r?(1"qBtrqHJ8-HM9t_Xi#2\]Se$LV_nSj#9g=)&AT10JI3HpYb;G;o#3H@#c#L7$;!8[mkF,dO16hrd^nSS0\#?$lA'5/SPWg3'kIfjp)_`K4p5a%MRAT#r1V0;0<_k$$$3&9>4j/5,RBC#ho+hr6/UI7LT!XT;J?;E9elc(1Pbu04F+"QSa4?U)Y?P#D52aU_"QKM+jJ7AWCNp1`ZQq`2b>K>/QFs&Q'<UWiB:sJ>`4Q=_]Dn/Al-r:uY0Er'M@*!="sDUHORrBE?Z7oF`dWFt?2-o*qQLEe?29V@:j(2S5`UJo\4>cT13p=uuc2`<"A5Jr"GS(1F*lfO>-%dp?&cA(FSgW2'*3(&m.7eBa4.k+O.h&&u207)p&s,b3.6S7C_H:D-eI/LiKSX=f9*L*ta!74FStYe1=`Z*M\J)+F%$ZZoA3<Y5*s7T;K0-mNL;h4Kk<-c8oseVR#NV3;oWjFaJe=Z$#[<HTj+q_d&-3M=jD!?K^!)XY"E>:#)C.m\8m*HtC_;WiMo7S-^c)GTP&>qEV3%]`&^U,+qh%9I+RqZd\AOhU5?:8Z/LMknR5U^SV)NRk-mP$7#,H)+8aC)1Npj*@EGKC1P\)VRN%CjV>$1S,aMm0a`MfVs5HaBJDeo04`k+B0GBd<U!*-W);If`Cf.??Y"'i+g=nJNj^ZkTN*Db:(WD/;+a6n$4>G(<=I'_&;uX`V3Iopr8ST[c'f"QfBL=MmaO'!VPGG'j5->=."fGodgq!U-)\SH7-3D(K]5E[m1/-iu-`S`oHJrNrm_nS\G\&Eq9K=L!h/$GZm?c/iTERc8D7S`Q.RrL:@3V=9"CF"R1]YYb67Iil,%B<f?M&Y.-A2#&AgH+pWPJ\uPF%8@(ilAP2#OQaeM>;LD@RZ(%/[s$EdSgNSWpT_BIRoZBgCPUY1a\6A;Lk:9A`ZBF'21RLCU!#OunK2Y0jM/2<O:a_8qPTe)n6r/sP4I.Pk4b]QMo=]>jY4J$j?3P>>P\uqDCBUgnTU/a<YE8ic\'DmANR*1.[jX6KE%H!5g`aqTa,%TuIXlJ#.4[#"4;N0e+FSC)W=t)7F]j0DP9)AF>e<XEg$LA/bnL;tO5`5(naQ`oHKG*JT8fTPI<i:dCuBuiiHaN!kJ]o_QbKg(?D)Y\>^-G2'ZA(,F<>d0PJUf#0WM;\FqFVl7)W?s''2P<$UBt\.>#sg!h=ED:fDP8oo`7g@llag8kqb)M\CM?0=QM:?8X4u4%VOlbUFO&[Q41?$c\'sMk'(Zmkt*r(HmNdo[*_pl1p!:M?=1]?iD,-=oA1DUq@O+J"7O<"%i1h#otRDkECQ/.c"b1psT(kA9kP46`BR9q6+j"n7n2t&)B,gXpCSo`(ODuqO:W?oFbZ#oHItS(lm[dSE'X'qB?^577iZ_REUu6*.s?fc4a&uPon6*@X=UEh21UXQdf&?F>!;nc"5YU?]`/(;mCd7,.gd7L84bM(8@3N~>endstream
endobj
21 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 2261
>>
stream
Gb"/ih/h%)&A[3#=6s-!;]C5*EPh4l!eh\,8DA7SV([_.`hKmV,e5)=nA!jQFqQ/iP?n;1l')ZpUt+)"[(AOQG/;!:fDLYMJE&i+3,ue-TRR&]?jG%CK=Cfm071)PdXmK"f(F40EBBj%bC@K-GAulq>H[@<Icu>!fmXJ:fK4k@o-65XP"M.k6GWgGEM:1"?7F>0aVc)i4=>_-alF?35=>I]SoA,faR1Shfcrik@AEWYY'eg7?*C!Y%dfS>$;b4H4%?lm?j?`rhMW$X>c0?2<qtVJlCI&3>rWuYUBtIYa9iJXQ(jAu3=^H5YV>mioV!:K]T*AnmkpuOUR'Ac^lG/9CU_+I[(K.A$s;_2pb@S0P[YR>2l)/V_9MS*<LY#0QKcZfCHASYPnA1DTrVi'Q+"39G.$oOp<X/=0Ua<^WmpS+[M+AR<`?Z)$E\UB*4UHAj\Dopq?&5hZM9F"5O+fVJ>VCfnP[/q*3RY_e(NA?Di6\(GbNr(]f&)fShBr#[c:kC#X'e?:'sOj]N'=^A2H?#(;-=qSp2nN_uhI=9po,dc>T\d;_%QZM66-3kOo7@7%:@N;ULV3Di'IomsVc8V]qs0@Ee4B.B+^d:4XZNqE$,=(_J4;>U2!mK+4`T<SFmPNVDN_<[G<66Y6[D0guhh.WrMn$VDZtp:IPY9G3.9#31hR,a8,_!=b]"$3Qkn<iOg\2a)h$7l46`>d"[FTd>"c9Wt(jf03lMf&$)dke9Uja+^Q\ml2-M+.Ci$"?4RB02l1h#o$Xpi>r9G16+)9JQ,%&'%d#phs]f-OV!X[5I7&EL.Z\qC6'QrnRAN;!KK+)^l*#<X>q:N-BbO;Wpaij1A$S6VC(WR\FC7TBu8$*Mh['EVDGeUM1R^`nSM4Rb#gAo-n%2j8n*PZ;\M1#m4)>MiPqe/-Q%?#27AmJZH"F(]M2\mNhJh[FT(bhS`/e4s5"*a!D+iK.JB\W*eL@#Yu\0_ie=6-78&*6Nkb)`k<6HEl[Q/:pYt!MP3$pX3;K(aF>8D@,BB4SB;+$n1i,"ZB->gTgXm4/MO><dW@>dF<7GV8Fu8<[0_1\W/56:V[+NQdVo$5V'UnSlk]N=</Bu`_/85[>H?Ga(\$c4A_GpR,AIP,-E9MW&:iOd8O%`/H%,lpIWD%o&"d(7!Q)@Q30rIVm"BphlSr<bgW$a?L,\/J$TYtoFo@air5:SM@l=e5AIJ]%8/29OpjnofkGek>-iC<^%XWR'fiFAUKRRTgPMWJqkNrQGZ).OST(.pe2@&0pAh-2&4!3P.sW:uYrf`D%2E'_7'GcUpi<hBC5lLS.&0`-6$<%!84UJaBalGa+T-93n]_iKY"`lJPK%.l'l7i=LCARdKX3-LgWk]`"b2SdEI:8O@POpR(GMR*Us$CF4gr),:tPhB3R-D.j4)Z/'84f$4[)Esd&O9'*VSj!^n93-cd@3!R+Y"b"`"MmrB=YS=)h?VMLQVmWC)l>\(g:^Dm_h_<>O>T,E:L(T6>TEsp2I,)'_Ju,Qj-5?C7X6k'0g12`$+hF6OYu)DqXf*,p7:+JW#l1>^EJJ.6htVp["d_:TU4hSJCu@hggF%&W*S7$!h"NYP\>Ik<JRecnF8]T1.5t>^?)jd8^8,`F`FG$*"\bGUDdU77te`LL?jJf*+^Zj4KdMs,k@=]<%2npi/2%N83>#;4YkF^.PXk:`I&dF>aW''N_/pWVN2EtV(/i0>\g'TnUiVR`8e\u:Bd;-n#3N%N0)&Zm=2[RpJ>P?">\nZ[(_'o$s#s'&#rWRQg39%b1V<Sk%*j_X,k]$N5;];I!oNT'!?7!U+Mg&=EVK.6J;ABA]o`UMjFbmqCK+i0lGQf:JAC$9^>-`2G>(8mtr&k-;M<I$QL8KPZ3km^i-I@Xp81_GAQH9@,#^!s/j]"n,-Y!h0=PE=R-,0#G_TVm1qMUQa\AJfD-G3qbsBf*>c\c2$EKNJThjf\C]'"G;[,fIdrCDhlAj!K#;A0=]$f;Np<h)X"14b6NL?k]R#5K\m/O2<<H46kA5cO.peWf1!E/>o62"9O#\]BLlEce%*Z]Hj+6+LpFZ#;D6]0Ao]&5c.JD1l_7W'ART5]tc,LWXD`'VG%X<H&MrjcX(@qpr*JN@2XO)1+9L2Ekn\MKE!3U3e;q*GK\Q/*j''<q"VOT/BLIA4LBnqQ?N/r/sM"U'HY#TGa`2(C7'V8l&e\$>m.Q2\'j?6H30J[N&]n_R`#'9b:Je3i]E;#U6fk^;'U'2\UGCtlfqH%bIHiF/OrM:;~>endstream
endobj
22 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 2935
>>
stream
Gb!;f969,O'#+6EoHb54-.)jfU4)TCT"C1iO6roOFFctRiXAC4"DNkprH<f-7EQCJ8BKH&;mK(RJ:=.5?\?83`.(J\%T@m:O)Xc`!OL^(!R*8<Gl/!=*\[N&BIHe'"GYNe)m79aO2:g>Z(qQ)g"g4oC"]']f$poEcb\-\N5")aX\qKb<+I<1Md.#D9]3'OWsqj7GU(\%(F"_pQgjbZ*e,>f]j7O*d,4DS0*V-Al!I9XG.uj)iVT5*g9-&H,MCT-^;)'T[,9D\$^b(dJeT9>q>+N/qU[-ar#TKDi*e&);FIaN"[p!;$K;K:Q%5C*Z6r.<'$p%K.q%;g<_!d4lC,O'N9SiuHl%aW[/rkQ18AFUV__mT`AnSo)]&h^MdLc;kejGI[b@M2ZF+[kMTZ4R[LBcK*)G:eS\W/YV#1$k,geoC!o*4hWTThkiiOVSS/gU@o!?/")qb#EEH[<1-h%)IR&da8o;Jt!N+L!BQrhH3<J'.>1VLu'i^.5k2Qs0'#+sf#Aob#nn3P3.,2h'Q+]C*"?Bm;-Uh-'ibEj%PL<Pf?6^eC$70o2nH,bC*do/\]-q1:F=5%kQQ"H=:4iDrs0&]%*aFHW$ASQaL!tQRf@>Sd/g-I/bO7m9G.V6OW&?CfpAsW_S\G.(JWISQ6VLh@N\AAE1@[A81K.(DaK+%+$'#g%OZCkj%BYiH-XSC`kCJB%/K1F.7o-Q\r3SG1hZNrmc/`Irhd?&+'H[96#aRPXZfka(CPcTa=bV!8Sp'dO:S;pV4rfCc\/7C.rBn&E7YV$X_Bp):9Q8G#;k"4Vh%WBFR)T0?O/m!2o-tH;Na2rJ$rF3QK2ENd``02V/Eq?kf:1j$cLuKntL,k='=t;E8%r3aaSqnrWKm!qEd-CU(;[<i2+gm_^qN2Mt4APE&R+/,HBjdLsj\KkAZ;A1dri$lPS22<"1MMloaKq5Uft[%JmDA@0qLSV6q[XJK+kJ;p8TtGp*YWeF,dU,tHc'H.@V<i7NL3/teKsL3QAhK89>nk&.Id3Bp%+L5>CE5ph@eXYQ\8.=Jn+OVl/sYG$G%L1C1VM\1iV/KJ_;"nl/+[@p&D<.1:M5SA(EYZGBs_eMPAC+\]bVh"/9h/6l3tL+qu426`V!f3]>-%/C`2S4r`j[>f)MT\gK:Y*U'(lOH,"*B5i+MS@cdkYiPVA-7@E*56Z+rAY'D-3h3@H7D3nCPpt#jZDm;hb^nr&(Z16%+Nd-<kR8mI@jMKX]u!nVQMEH-mhq%ME5hDc,NfF0L`aX:9U!:JB6o%\<^*(j^#4%`Nd<0Q020G6)afFX^;R1IapB3T.N]fhU*3csST5;qQ\^V),oGH"2b"mp8AIuDgge1(s,&U8p+ZL5)apgTT)^sK%B'WmYYr)<C&lMn^&*IMAQ<7J*7IBQQq;miC\5aq=V9tJ)=p8@0#orfBq9#t8n4\'9/^@M-FfoZ42QT4))`4?Hj_AA@\R(BS)^efK9I+=NY%oLA"tV2R3<DO^j6_?<5X+@EnodSTeg^bor5\8_%4OMiDB`P\\s5gNiPe!(,=hF\5\H]G1BA3>YefcJHl%V692;27Xn01BN9'S[#mQ#Sf>$PbR5JX0kp<A7J1XIMsJq$)SGA?<^Bnd2\`;h54.?U^7e*\_g1\M*6s&"l[L7I^]"$(EPa&jS<R-Q1;`Qkd"BUHgTlZrq.B9edfblTUe)R?Ce7WpnPl"hrq@QmlXB#9#,!dF5RYrnN:dcClTfL!O3(N8PVY5R,O9oHCcX^'5&NsKhEnEXmXNamZrT0=$93ue5^5LX;J;^20q5h1=ol2o6q>rl*/4?PC[D;dAdrn4e1TR[K5MOY(eb<%2LZYDGW0_-_OF-i*;9Zgc&HF]fY?)iSMdZHSTR;?3"B.]D*R6-)pDco(P#r!^b`7_YQGm7T1+n"G!T:jbA&YS:d"ark`--P=Wil1DKO<be%EIY8)bQo>!&-WqZN=UA'n2Zg?*4Ojn^CWcs4?67@VG`Gi4iS.g77(YE@hB]0[WD96l@/(Y.ROZAWQ<?7gg>^<q?41kP,@eSNh9%DVEAE>F?PGp:XBZ65+BkHZQlC4;UW?:-'jYX!/0@9l<LW;&JEnMas>;1rKqlYLq3/I-e9O0>1S@Ui0&i7Djj=7>S*S_=d/;iHDG"o3m,+qpGYHX9G9B=B>#10ISaqq:Xk7?rt%:HXIYm?m__Hps\ZCnA%mLFWschrg`%FP(ucic:*>;]@#9&/NWh=BHl]D8gSiYJ&o#>cU$K]f:5;=6#eRHm-kEFQ;M`PMCX8%t^W*61@%%;%<+':]bf.fX+Qh)3\cZSnngK2K&>Nd-<9'lWf%iI3;[cL;f:Vk/e*o2Ro(r.lu2n`H`)#;>Xuo(`;A&;]+hQ6Bk%ShB9ti!E=*p\<3@NefeA:>/S/kJ"i^;QE.]@Uskm+CH=+^fCRH-o[I^Y.D*BOf_R$,@&'[*e63XF;/oL?Gp@ll74Hs%l*9kJ.oM1BF=Gq0UGa>8/.R6:/\PS;-K=W1I6l-^[]=):W^,;O$:](eN3=3Ij9cik(itN$rPm@J@*d2!"940nD-:2c?-giU%k/\C'SFQOCd`MmK7,+^L\[d`Y.MIPJOZ]eOU#'JSTnac.%9LO0X9fW1h48''2))GHJ@L`-9K's/3"Kd7l(&l;gK7>*g'!RkGOe6Eh\,coc8D:4]h*CUM<:_MQ8g%PO"]!<YgB#odd["QoaS-VS>aA/7D*^OFe)Z/0%RSp!NQT#f,611^*6c&hC$2f+1Rqbc0/$cnA`5OU*MDa*@Wk(<dh9Y$41qo@3IPh'NH`R6!Lf0jXJ;lAhbe;k9IY?3kYtPn<%O4b*R&9a^EGIUPjBK1RZ?C19E(f6_5SXrq+J;\rrgB/V4f!@UY8\oNf'J'HXF]jEL?QR8(>DV@$J%pqNd)F*1\'K63V(jC.UY5/'SK@M>N$UAnMHQp8EIf]7[gZ8~>endstream
endobj
23 0 obj
<<
/Filter [ /ASCII85Decode /FlateDecode ] /Length 2219
>>
stream
Gatm<9lo&I&A@sBlq@qP1Ch<@M9X/FSM[ItYoT[Sp]?S>KSUljJ@)&#hd''S,U]lWAF-R3&d7]IpYkKl*O,(c0qWFiE&E?Ymi?@PR*NP</K^k!E&0ZSG.&EZcp2,qg\Y#Z4&P4Wo5D%0$-m_e^p._-$XI^!QKO#ecH]g>IgMHFF0.6iQghcuWChC;GElKP==2ruAf4N08N,`cr<h$*[,Jj$'.Z+Knr>:]9_KOB8*'(/j"6/YG\dOii1n9!@8?+lcO+>/a!:K&hM?'nc+&a6_<B8aO5Y.,<uc<.8e)"L,=(Bf/ib>OEi(k@.Zl(/!Ks'b$13:G*r&'q'*SFs!6"G]&1J)U6S:Y?4GR$q;T(*iW?>\XnT.__]"msOJM8`u?qD\c.$TNJ`(QD+XB8>=VHWF'eLVFiBJcIl-oW+OC5R?bXCT,H7$JP$Z;S7'<mK<Q<6eC5kq5g!BHWNi.9@^#>X0bTkTu*m/G#%D--W4.cs]%CnUs#iE4m`4@@ep61?YkW8\+0f1Q:+_Cm/QoA+9n`Pgq0<R>Xrm`(kjG6=me;n\]<1Ga@AN5o>17U3tT,Ye16[N1]?j%:P7em<]WhVZu?Y#k;TNFh*JXJsrTR[=JtZBcq>G?BUNQc_#lR\P\l;aXH5=Qb!9(mjQeXYaarr=M-JPn.]nts+!@VEh2Z,/"Xj11[knSOG$D7Oede:@-6H1g@4W9D]`SJ2TOt?29_?0bl@@iNBnerYE6<_Eh#I/.#1M*'T](W?nkSpK:YRB?_J3qURYm8?C>HiK<&(7kFa,p`og0r:cL1A'$Wi1aMJ)![$),Up0_4%1VjWL/]o@OL)3OW-fMtfPX(oZ4J?(=_R3to1jd)Y4H@MM>CL:h-tG'(%Ds_^MQn/'&fH0]mpJ^@5&*YjT)H]_d>V7+.3hG/;9a_$'XrCQD<XI8/@<11BZWBm+R@1X<%Hm!8Yn#KQ&D)6XJ5OJ.eHA?MO_=fc<3du6Z-uC`-:2o\["DIkR"Rk#6tCJ^ek$TH%G[<WsHt69IloE.b>KPlI.LeK$V[D!km"cOrO@'WELdsacEDL2io3M.g/0a.hscM2,on_?o^SGDtY<(gYpP>N`j3_i6?P[Q,UH$,:#A%$QAh>d1Mq9[6.=*o6C6r*Win'YU3X%.SraY";W4fnpqklNVa7;>T53/SDos!)"pmdR`oR4PD^dTmMePo'SV;ZPtBM[a8U>SX6lmec<C)!RZFJ^g-d_njlW67@-=+5<"uc`C;OIHlY*%r1Gi$1W6MaLOsnYE0"[Ji\A.Zp]GINT+u?5lfih`Zi@([Q76Va4'3\Mu6k4GHaip1VG(_OrPL(<T?q#=9IFG%R1sM#qT/\ffcb.)s-NGq"oiVriVYP4JK@"J)U1RU?iKGj*Zi+#g;dISI9uS0rWnT%n/4Nin4)0cp=Q+MkN!Cqa=-p242mFCHG6<'9-@_DiG]XI7N8_1XB[@eZF3Ik/L!dqA&Eu)hO+1;9]jM%.kk8973?@5&Go8OJroD`&QZjO&`A'$MVGpMRC=7*#B$sQ%q1=lVVV59lg+\NWGP1(8)r%n'gO21Kc&j.\dC4]=2;R,t=>EL4(pIh2RaaY\/^Nt@I)i5C0tES8%Wq!Lr1@H'I"=qhnbq$]:K&])E<KU*e$[+P*)gI?([F]+.^1X?k3^%*kV4B=*LS0",F\3`qL!csGLKjM1^)pbpGf9K$H.V"Z#UK0e)?RTfEiG>7/hB^7Zm2AO<r65%BMP>\udQ^.FpR[T6MQ[j4`7NXS2oH3#;/JY'6=E^"<7:73OC$/pNi#6;YkK+L(6&Nr1Njl+R%JH-HFTm^I',1+]<$;8O*6E03*tCo<-;)al(<l+Qp"<d<Z]$.;&_$hm(B^N?@11Qc/#WaC<7DrY*WIV8M57Z>njk)3N2^qL`uZ!aP#ahi#n[b(#i_mC2&iDP0H?a,@[D9'$5o,9g+>M[0P"1M4'7)kL;"(aO[[PdLr6Nc?!M/NLI59Y+i3O/&,6&,NPs6BVT9N\.8(puN=cDgt\HIlodm>TCcl@+6[AruDn\d,>$p51"eE:pie652NsH'`9X^K7unXoV`H&ZNP7n*?B!p?2aQIm8<?Z[>laNE`i,h<6VJcXt8T+0Z8ngNsJ!4`Y'Va7P#]KB>WZ4GaP<c#kfZ5+<JYcO:;l%!EKDK/mg*_f`FfVg7[K%]U1:C0K&1Ha+Oa_F[H/)K.;&>_-P07+C.0/t2<Wo*]42"2ZeF#6~>endstream
endobj
xref
0 24
0000000000 65535 f 
0000000061 00000 n 
0000000112 00000 n 
0000000219 00000 n 
0000000331 00000 n 
0000000436 00000 n 
0000000641 00000 n 
0000000846 00000 n 
0000001051 00000 n 
0000001256 00000 n 
0000001461 00000 n 
0000001667 00000 n 
0000001873 00000 n 
0000002079 00000 n 
0000002149 00000 n 
0000002443 00000 n 
0000002548 00000 n 
0000005684 00000 n 
0000008623 00000 n 
0000012189 00000 n 
0000015842 00000 n 
0000018796 00000 n 
0000021149 00000 n 
0000024176 00000 n 
trailer
<<
/ID 
[<a125e8225ed1f3ccf8757c9a8d572b8e><a125e8225ed1f3ccf8757c9a8d572b8e>]
% ReportLab generated PDF document -- digest (opensource)

/Info 14 0 R
/Root 13 0 R
/Size 24
>>
startxref
26487
%%EOF



## Questions for the product owner
-
