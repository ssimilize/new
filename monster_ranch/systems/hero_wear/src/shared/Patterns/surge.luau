--!strict
-- Made by tools/pattern.py out of patterns/surge.toml and the drawn sheet; read by Build/Pattern.luau. Not to be written by hand.
return {
	forms = {
		trunk = {
			{ 2.124, 0.457, 0.49, 0.348 },
			{ 2.309, 0.468, 0.506, 0.365 },
			{ 2.505, 0.474, 0.495, 0.376 },
			{ 2.668, 0.474, 0.463, 0.376 },
			{ 2.831, 0.457, 0.419, 0.348 },
			{ 2.94, 0.425, 0.343, 0.305 },
			{ 2.995, 0.37, 0.294, 0.278 },
			{ 3.049, 0.272, 0.272, 0.272 },
		},
		sleeve = {
			{ -0.806, 0.27, 0.425, 0.468, 0.009 },
			{ -0.588, 0.261, 0.376, 0.414, 0.005 },
			{ -0.457, 0.229, 0.305, 0.332, -0.022 },
			{ -0.359, 0.196, 0.234, 0.256, -0.054 },
			{ -0.272, 0.158, 0.18, 0.196, -0.093 },
			{ -0.196, 0.114, 0.142, 0.147, -0.136 },
			{ -0.065, 0.071, 0.087, 0.087, -0.18 },
		},
		hips = {
			{ 1.47, 0.501, 0.392, 0.414 },
			{ 1.742, 0.544, 0.425, 0.436 },
			{ 1.96, 0.49, 0.414, 0.403 },
			{ 2.178, 0.436, 0.37, 0.37 },
		},
		skirt = {
			{ 1.133, 0.86, 0.79, 0.697 },
			{ 1.285, 0.833, 0.773, 0.675 },
			{ 1.416, 0.806, 0.762, 0.652 },
			{ 1.52, 0.772, 0.739, 0.639 },
			{ 1.69, 0.699, 0.68, 0.56 },
			{ 1.906, 0.577, 0.517, 0.446 },
			{ 2.069, 0.457, 0.468, 0.359 },
			{ 2.232, 0.414, 0.457, 0.327 },
		},
		puff = {
			{ 0.697, 0.103, 0.121, 0.078, 0.366 },
			{ 0.775, 0.255, 0.315, 0.301, 0.35 },
			{ 0.815, 0.298, 0.372, 0.368, 0.353 },
			{ 0.867, 0.334, 0.421, 0.429, 0.362 },
			{ 0.919, 0.355, 0.454, 0.468, 0.374 },
			{ 0.984, 0.366, 0.48, 0.494, 0.381 },
			{ 1.05, 0.366, 0.493, 0.499, 0.381 },
			{ 1.141, 0.355, 0.498, 0.486, 0.374 },
			{ 1.361, 0.327, 0.436, 0.436, 0.365 },
			{ 1.546, 0.294, 0.392, 0.403, 0.365 },
		},
		sock = {
			{ 0.305, 0.267, 0.436, 0.285, 0.365 },
			{ 0.392, 0.261, 0.338, 0.285, 0.365 },
			{ 0.468, 0.261, 0.31, 0.292, 0.365 },
			{ 0.544, 0.274, 0.317, 0.318, 0.372 },
			{ 0.649, 0.269, 0.309, 0.309, 0.369 },
			{ 0.806, 0.218, 0.24, 0.24, 0.365 },
		},
		boot = {
			{ 0.065, 0.194, 0.493, 0.123, 0.369 },
			{ 0.105, 0.233, 0.538, 0.21, 0.371 },
			{ 0.131, 0.253, 0.56, 0.245, 0.371 },
			{ 0.183, 0.268, 0.578, 0.269, 0.371 },
			{ 0.235, 0.268, 0.575, 0.277, 0.37 },
			{ 0.274, 0.262, 0.556, 0.279, 0.369 },
			{ 0.301, 0.257, 0.528, 0.28, 0.368 },
			{ 0.366, 0.246, 0.407, 0.278, 0.365 },
			{ 0.457, 0.229, 0.272, 0.261, 0.365 },
			{ 0.599, 0.223, 0.256, 0.256, 0.365 },
			{ 0.697, 0.191, 0.218, 0.218, 0.365 },
			{ 0.784, 0.109, 0.131, 0.131, 0.365 },
		},
		cuff = {
			{ -1.361, 0.256, 0.272, 0.261 },
			{ -1.263, 0.189, 0.252, 0.233, 0.046 },
			{ -1.22, 0.267, 0.283, 0.272 },
			{ -1.198, 0.204, 0.245, 0.218, 0.048 },
			{ -1.089, 0.256, 0.272, 0.261 },
		},
		collar_on = {
			{ 2.287, 0.544, 0.501, 0.359 },
			{ 2.559, 0.577, 0.506, 0.365 },
			{ 2.723, 0.599, 0.485, 0.359 },
			{ 2.821, 0.588, 0.441, 0.354 },
			{ 2.886, 0.566, 0.397, 0.338 },
			{ 2.94, 0.523, 0.354, 0.31 },
			{ 2.995, 0.446, 0.327, 0.321 },
			{ 3.049, 0.327, 0.318, 0.318 },
			{ 3.158, 0.314, 0.314, 0.314 },
		},
	},
	lines = {
		collar = {
			form = "collar_on",
			grow = 0.000,
			low = 2.2869,
			step = 0.02614,
			reach = 0.1416,
			rows = [[
66530,(############################################################################################################&+/35
<<;951,'##########################################################################################################&+048;
DDC@<72,&########################################################################################################&+16;?C
MMJGB=71*$######################################################################################################$*06<AFJ
UUSNGA;4.'######################################################################################################'.5;AGMR
^_YSLE>70)######################################################################################################)18?ELSX
ee`WOG@92*######################################################################################################*29@HPW_
hhbYQHA92*######################################################$$$#############################################*29AHQYb
iicYQHA92*#######################################$&&&&$######$(*,-,,)&##########################################*29AHQYc
hgaXPHA92*#####################################&),../.,*'###&+/245531.)%########################################*29AHQYb
ff`VNF?81*$###################################(-14677642.*&(-169<==;840+&#######################################*29@HPW`
dd^TLE>70*()**(&$############################).38;=??><950,.38<ADEEC?;61+%#####################################%*18?FMU^
baYRJC<5/-/1220.+(##########################'.49>BEGGFC@;6238>CGKNMJFA<60)################################%'****+/5<CKRZ
__WOH@:31479::862.*%#######################%+28>DIMPPNKFA;67<CINTVVRMGA:4-&##############################(,/1332003:AHPW
[[UME>846;>ABB@=950*&#######$&((((&$#######(/6<CIPUXYVRLF@:;AGNUZ`_XRKD>7/)&'((((&###$&((((&$##########$).379;;:8548?FMU
ZZSKC<78<AEHJJHD@;51-)%###%(+.0110.,)&####%+29@GNU[ab_XQJD>>DKRYafe_VNG@92-,.011/-*(),.0110.+(%########)/49>ACCB?;77=DKT
ZYQIB;8<BHMQSSPKE@;840+&$'+/368998641-)(**+.4<CJRYagid^VOHBAGNV_ejhbYQHA93246899740.146899863/+&######(.4:?DHKKIFA<9<CKT
ZYQIB<;AGMTX[ZWQKFB?;60+)-16:=@AA@>;83//12227=ELT[dkmibZRKEDJQYbhmjcYQHA:68;>@AA?;658;>@AA@=:61-(%')*+-28>DJPTTRLGA<=CKT
ZZSKC>>DKRYadc^VQMJFA;50/38=AEHIIHFB>9669;:89>FNV_fmple_VOJINU[dknjcYQHA;;?CFHIIFA<;>BFHIIHEA=83.,.12335<BIPV[^XSLE?>DKT
[[UMFAAGNV_ejhc^XUQLF?9349>CHLPRRQNID?;=ACB?<?FNW`hosoic[UQQTZbhnojcYQHA>AFJNQRQLFA@DINQRRPLHC>93158:;::>ELT[bd_WPICAFMU
`_XQJFFKRYbhnnieb^XQJC;68>CIOTXZ[YUPJD@CGJIFBAFNW`hotsmgb[YY[aflqqjcYQHBBFLRVYZWPHCDJPUY[ZXTOIC=87;?BCB?@FNV`fhc[TMGFJQX
cc^VQMMQW_elrsplid[TKD>:=BHOUZaddb^VOHDGNRQMHFIPWahovwrmheccehlqtqjcYQIDFLRX_baYQIDHOV^bddaZUOHB=<AFJKIDCHPXahkgaYSNMPV^
ghc^XUUX^diouywrlf^UNGCACHNTZbgklhbZSLGIQWXTOMOTZcjpw{xsolkkloswwrjcZRKHKQW_dgbYQIGLSZbhlkgbZTMGCBFLQTPJGKRZcjnkf`YVVX[b
mmiea__aeiotz~|vohbYSNJIJNTYagmrrlf_WQMNSZ_[WVWZagmtz~~zwtsstwz|ysle^VRPSX_diicZSNMQW_flrrmgaYSMJILQWYUPNPV^elqpkfb``adh
rsplhgghlptz~~~yrlf`YUSRSVYaflrwvpjd^XUUY`dda`acflqx~~~~~|{{|~~~|voic_YXZ`ejnlf`YUUX^djpvvqkf`YURQTX^`[XVX[ciouuqmjhhiko
yyvspoopsvz~~~~|wqkfb_[Z[_bfkqw{zuoiea__bfjkihijmqv{~~~~~~~~~~~~~ytnifcbdgkospkfb__aeiouz{vpkfb_[Z[`dfda`adhmsyzwtqppqsv
zzywvuuvwyzz{{zzxuqmigedegimquxzywtokhggilprqpprtvxzz{{{{{{{{{{{zywtpmkjlnquwuqligghkotwyzxuqmigedehkmkihiknrvyzyxwvvwxy
rrrrrrrrrrrrrrrrrrqpomlklmopqrrrrrrqpnmmnpqrrqqrrrrrrrrrrrrrrrrrrrrrqppopqqrrrqpnmmnpqrrrrrrqpnmlklmopponopqrrrrrrrrrrrr
jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN
EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE
========================================================================================================================
555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555
------------------------------------------------------------------------------------------------------------------------]],
		},
		belt = {
			form = "skirt",
			grow = 0.054,
			low = 1.5246,
			step = 0.02614,
			reach = 0.1416,
			rows = [[
((&######################################################&)**(%#######################################################$'
..,)$###################################################(,/00.+&#####################################################&*-
6640+%#################################################).378862-&###################################################&-15
?>;71*################################################'.5:>A@=93,##################################################$,39=
GFC>7/'##################################$$##########$,3;AFIHE?80'############$$###################################)18?D
ONJD<4+%%(((&##########################&*,,+'########(08@GNQQLE<4+%$&&&#####'+,,*&################################%-6>EL
WWQI@7/*,/10.+&#######################%,1443.(%&)**)'+3<EMUYXRI@8/*+...+'##(.3441,%#########################$'***()19BJS
`_VMC:20479862-'######################+28;<:4.,.1221-/6?HR[b`VMD;3036763.*(-4:<;82+########################&+/222/.3<EOX
ecYPF<56;?A@=94.'####################&/7<<<=93269;;8428BKU`gdZPF<56:=?=:50.29=<<<7/&######################'-26:;:636>GR[
gf^QF<7;AFIHE@:3,$###################)29;;;;;79=ACB@;7:CMXcig^QF<7;AEGEA<735:;;;;92)#####################&-39>ACA>98?IT_
ig^QF=:@GNRQLG@91)###################+4:;;;;;;?EHKKGA:;CNYekh^QF=:@GMOMIC=77:;;;;:4+#####################+29@EIKID=:@JUa
ig^QF==DMUZYTME>6-$##################,5:;;;;;>EKQTSNF><CNYekg^QF>=EMUXVPJB;8;;;;;:5,####################&/7?FLRTQJA<@JUa
gf[QF>>FPZbb[SJB90'#################$,5:;;;;;@KSX^ZSI@<CMXcieZPF>?HQZa_XPG>:;;;;;:5,$###################*3;DLTY[WNE>@IT_
edYOE=>FQ^fhbXOE<2)##############%&&(,5:;;;;;CQYad`UJ@<BLVbgcXND=@JT`fe_TKB<;;;;;:5,(&&&%$$$###########%.6?HQYbc[QF>?GR[
baWMC<=FPZejf[QF<3*%###########$)-././4:;;;<@LV`ghaUJ@;@JT`e`VLB<@JU`hicXNE=;;;;;:4/.//.---,+'#######&')1:BLU`ff^QF>=EOY
`_UJA:<DMWbhg^QF<3.,*&#########*04676569=<<@HQZdjg_TI@:?HR^c^SI@;?HR^fkf[QG?<=<<=965677655543.)####'+.//3<EOYchdZPF=<CLV
^[RH?79AJS^ff^QF=7541-(#######(06<??>==<==>BKU`hicYPG>9=FPZ`YPF=8=EOYcjh_TI@9;<==<==>??>====:5.'##).36777=FQ[fhaVMC;9@JT
[[QF=66=FOYce^QF?==<94/+)(&$#$,4<CFGFEEDCA@DMXcif_ULC;6;DNX_WMC;5:BLU`hiaUJ@9;?ACDEEFGGFEEEDA;3+&(/5:=??=>FQ^ff^SI@97>GR
[[RG>98<CLU`d^RHCDED@;6310.,*)/8AIOPONMLKIFGNYdhcYPG?85;CNX^UKA958?HQ[ehaUJ@<AFIKLMNOPPONNNMG@7.*-5<AEGFCAGQ^ecXOF>::?GR
^^TJDA?@CIS^d_TLJLNLGA=;98641029BMUYXXWUTROLPYdf_TKC=:;?FOY^VKC=::=ENYdhaUJA@FMQTUWXXYYXXXWTLB92/29AHMPOJFHR^eaVLD@@BEKT
aaXQKIGGIMU_ebYTRUWTNHECA@><987;BLV_bba`^ZWTV_ff^RICAACFKT^`XOHDBABFNYdhaVKDDKSY^`abbccbbb`XMC;778=ENUYWRLKR^ebWNIHHJLQY
fe`XTRQQQU[ciga[[_`[UPMKIHFDA@?@CJUahjihfc`^_dih`UNJJJKNSYbd^UOLJJJLR[eibXPKLPXafhijjkkjjidYND@???AHQ[b`YSQV`gd[UQQRSUY`
kkfa^ZZZZ^cinmheeghc^XVTSQNLIHGGHMVbkpqpnkhfgjnkd[VTSSTVZagid^XUSSSUYahkf_WTUW_flpqrrssrqmeYPIGGGGHLT_gfa[Y^ekic^ZZZ[_bg
qqmifddddfjnrqnllmmjeb`_[YWURQQQQTZdlrssrponnqsoic`^^^^`chmnjea_^^^_bgmpke`^_aekpssssttssog_VRQQQQQSYcjlhdcejoojfdddfgim
qqpnmkkkklmmmllllllkihgfeca_[ZZZZ[agklllllmnopqpmjgffffhjmppnkigfffgilpqokgffhjklllllllllkhc^ZZZZZZ[afjkjihjmopnlkkklmop
jjjjjjjjihgfedddddddddeffdcbaaaaaacdddddddefghijjjiiiiiijjjjjjiiiiiiijjjjihgffeddddddddddddcbaaaaaaacddddddeghijjjjjjjjj
bbbbbbbbb`_^[ZZZZZZZZZ[__^ZZZZZZZZZZZZZZZZ[^_`abbbbbbbbbbbbbbbbbbbbbbbbbbba_^^[ZZZZZZZZZZZZZZZZZZZZZZZZZZZZ[_`abbbbbbbbb
XXXXXXXXXVUSSQQQQQQQQQSUUSQQQQQQQQQQQQQQQRSTUVWXXXXXXXXXXXXXXXXXXXXXXXXXXXWUTSSRQQQQQQQQQQQQQQQQQQQQQQQQQQQSTVWXXXXXXXXX
NNNNNNNNNMKJIHGGGGGGGHJKLJHGGGGGGGGGGGGGGHJKLLNNNNNNNNNNNNNNNNNNNNNNNNNNNNMLKJIHGGGGGGGGGGGGGGGGGGGGGGGGGGHJKLNNNNNNNNNN
EEEEEEEEEECBA@???????@BCCB@??????????????@ABCDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEDBAA@??????????????????????????@ACDEEEEEEEEEE
==========;:9877777778:;;:87777777777777789:;<=============================<:9987777777777777777777777777789;<==========]],
		},
		skirt = {
			form = "skirt",
			grow = 0.000,
			low = 1.0890,
			step = 0.02614,
			reach = 0.1416,
			rows = [[
#####'-26762-(#####################$*.000-(##&*-.,)%#######$$$#######%*-..-*%$(-000.*$######################&*,,,)%#####
####%,38<=<83.(####################*/46763.)(,0343/*%####&)*+*)'$###$*/3553/+*.36764/*#####################&,0232/*$####
**)'*29?DED?:4.&##################(06;>?>:50.38;<:61+%##(-12331/+'#$+17;==;7215:>?>;60(###################&-38:;:61*##&)
221.07?FLNLGA;3+##########$$$####&.6=CFGFA<649?CDB>82*'*/58;;;973.)*08>BEEB>97<AFGFC=6.&####$$$###########+3:?BCB=7/)*.1
::966<DMTWTNHA80($#####%)+,-,+(%%+3;CJOPNHB<:@FKMJE?70-17<@CCCA>:50/6>DJNNJE?=BHNPOJC;3+%%(+,-,+)&#######(19@FKLID=50159
CC@=;@IS[`^VOF=4.+)%##(-1355430,*08AIQWYVPHA@FMTURLD<548>CHKLKIFA<65;CKRWWRLECIPVYWQIA80*,0345531-(#####&-6>FNSURJB:68=@
KKHEAENXbge_TJA9530,(*/48;===;7304<FOW`b_WNEELT[_ZSJA99?EJPTUURNHB<:@IRY``ZSKHNW_b`WOF<4037;===;95/*&')*,2;CLU[_XPG?<?DH
TTQLHJS^gmkdYOE?=;83/17<@CEEEB?:67@JT_fjf^RJJRZcfbXND=?FLSX^`_ZVPIB?DNWaghbYQNT^fjf_TJ@76:?BEEEC@<71-.1337?HRZcf`UKCBGLQ
^^YUQRXbkrph_SJEEC?958>CGKNNMJFA<<CMXclpkbWPPXbilg^RHBELTZafhgd`WPHDHR^gnnhaXVZckplcXMC<<AFJMNNKHC>8459;:<CMWbikeZPHHNUY
ffc^YZ`gpvulcXPLMKE>;?EJPTWWVSNHCAGQ[gpuof^WX_goqkbVMHKSZcimpolf`VOKNVakstnfa`cipupg[QGACHNSVWWTPJE?;<ACBAGQ[fnpi_UOPV^c
nnjfcdgmu{ypg_VUVSLDBELSX^ab`[VQKHLU`jtxskdaafmtvoe[TQSYbipuxwsmf_WTV^fowysmihjovytj`ULHKQV[`ba^XSLGCDHKIGKU`jrtmd[WX_ej
uurmklotz~}ule`__ZRKIMSZafijhe`XSQSZdnw|xqkiimsyzsjb[Y[bhov|~~zsle`^_dks{~ytqprv{~wndZSQSX`ehjifaZUOJKPTQNRYdmvxrjdabfkq
}}yustv{~~~zrkgffbYSRUZchmqrplgb[Y[biq{~~wsqqty~~woieceiou|~~~~yrlhfgkqy~~~|yyz}~~{qib[Y[bglprqmic^WSTX[YVYaiqz}wplijmrx
~~~}{|~~~~~~xronmhb[Z_ciouxzxsnieceiov~~~~zyy|~~~}vplklpu|~~~~~~ytpnorw~~~~~~~~~~~~voieceinsxzyupje`[^bdb`bgnv~~}wsqrty~
~~~~~~~~~~~~~zwvtniedfjpv|~~~zuplklpu|~~~~~~~~~~~~|xtstx|~~~~~~~~{xwwz~~~~~~~~~~~~~|uplklpuz~~~|wrlhefiljhjnt{~~~~{yz|~~
~~~~~~~~~~~~~~~~{upmlnrw}~~~~~|xtstx|~~~~~~~~~~~~~~~|{|~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|xtstx|~~~~~~ytomnpsrqru{~~~~~~~~~~~
~~~~~~~~~~~~~~~~~|xuuvy~~~~~~~~~|{|~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|{|~~~~~~~~~{wuvxzzyz}~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~}}~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~}~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~]],
		},
		waves = {
			form = "skirt",
			grow = 0.000,
			low = 1.0345,
			step = 0.02614,
			reach = 0.1416,
			rows = [[
########%&%#############################################################################################################
#######),,,)##########################&&&#######$#######################$$######&&&#####################################
#####$*04540+%######################'+./.*%###(+,*'###################'+,,+'##%*./.+'########################(***'######
#####*17<=<72,%####################(.36762-'&+0342.)#####%(*+*)'#####).3553.)(-26763.(#####################$+0232.(#####
**(&(08?CEC?93+###################%.5;>?>94.,27;<:60)###',02331.*%##(06;==;61/49>?>;5.%####################+27:;:5/'##%(
220..5>FKNKF@91(##########$$$#####+4<BFGEA;438?CDB=7/(%).48:;;962-''.6=BEEB=86;AEGFB<4+#####$$$###########(19?BCA=5-')-0
::854:CMTWTNG?6-&######$(+,-,*'##(1:BJNPNHB:9?FKMJD>5-,06;@BCCA>94.-4<DJNNJD><BHNPNJB:1(##'*,-,+)%#######%.7?FJLIC;3.058
BB@=:?IS[a^VNE;2-+(###',035542/+(,6?HQWYVPH@>EMTVRLD;227=CHKLKIFA;539BKRWWSLDBHPVYWQH?6,(+/245530,'#####$*4=ENTURJA848=@
KKHDADNYdhe_UJ@8530*&).48;==<:72.1:EOXac`WNDDKT[_ZSI?78>DJPTUURNHB;8>HRZaaZSJGNW`caXOE:1.27:<==;84.)%&)*+/9BKU[_YPF=;?DH
TTQLHJS_ioleZOD>=;71-06;?CEEEB>955>IT`gjg_SIJR[dgcYNC<>ELSX^`_[VPIA=CMXbhhcZQNT_gjg`TI>559>BEEEC@;60,-1225=GR[dfaVKBAFLQ
^^YUQRYdnusj`TIDEC>737=BGKNNMJFA<:BMYenrmdXPPXckni_SHADLT[bfhgd`XPHCHR_hopjbYV[emrneYMB:<AFJMNNKHC=8349;::BLWckmg[PHHNUY
eec_ZZairywoeYPLMKE=:>DJPTWXVSNHCAFQ_isxrh_WX`ipsndWMHKS[chjkkjg`WOKNWcmttohb`cjsxsi_QFACHNSVXWTPJD?;<@CB@FQ^hpskaVOPV^c
ddddcdhovxupi`WUVSKDAELSX^ab`[WQKHLUbmw|vmeabfknpoh^TQTZcffddegif_WTV_horqolihjpw|wmbULHKQW[`ba_XSLFBCHKIFKUbkrtof^XX_cd
ZZ^aeintwsnjgd`_`ZRKIMTZbfijhe`YSQT[fqyytokhhhggjmkc^Y[bdb_ZZ[`dgea^`elmkiijlmnptyyqf[TQSY`ehjifb[UOJKPTQNRZdilpqleaab`[
QQTW_emstmfbabcegcYTRU[cimppolgb[Y[cksvrmihgeb__bhkiecdd`YURQSV[bfgfgklhcaacfhhimrvskc[Y[bgloppnid^WSTY^YWY`bbejoplhd_WS
HHKOV_fnng_XWY_dihb^Z_djopnllljgdcejptqkfa``^XUUYahmljgaXQLIHIMSYbimnnhaYVVY^``afkqtpjecdgjllnrspkfa[^bec``^YX[cjpng_VOJ
@@BGNV`hiaWPNPU[diiedfkpqlgddddddeinsrkd^XVVTOLLQYclojcYQIDA@AEJRZdlpkcYQMMPTVVX^dkrsniedddddglqqolhefilhc[UQOSZeljbWOGB
88;@GOYccZPHEHMU^fkllnqsnf_ZZZZZZ_djple[UOMMKGDDIR^gje[RIB<98:=CKT_gkf[RIEEGKMMOU[elpjd_ZZZZZ_eijjjjkmnlf_UMHGKT`fdZPG@;
0039AIS[^TJB>@FMV`hklmonh`VRQQQQQU[dif_TLGDEC?<=CLWad^TKC;51026=DMWad`UKC==?CEDGLT_fid[UQQQQRV_bbbbcglkf`VMF@?ENYa^TJA:4
((,3;DMUUND<79?FOXaddfhfaXOIGGGGHMT^b`VME?==;746=GQYZVME=5.)(*/6>HQX[WOE=658;==?EMV`b^TMHGGGIOUWXXXZ`ed_WOG?98?ISYVMD;3,
##%-5>FLMG?6028@HQXZZ^`^XQHA????@EMUXVPG>8543/-08BKQRNG?7.'###(09BJPRPH?7/-03458>GPVXUME@???AGMNNNOQW[[VNH@922:DLROG>5-&
###'08@DD@91*+2:BJPRRTUTPJB;77779?FMPNHA81-,+(&*3<DHIF@91(#####*4<BGIGB:1)&(+,-18AHNPMF?9777:@DEEEFINSSNGA:2,-5>EIGA80'#
####*29<<93+$%,4<BGIHKLKHB<40///28@EGEA:2*%$###%.6=@A>92+######%.5;@A?;4+####$%*2:AEGE@82///49<===>AFJJF@93,&'08>A?:2*##
####$,1442,%##&.5;?AABCB@;5.('&'+29=?>94,$######(058972,$#######(.48984-%######$,49>?=92+''(,245556:?BB?92,&##*17983,$##
#####%*,,*%####(.4899:;:84.(####$,25762,&########).00/+%#########',010,'########&,26752,$###%*,---.27::72+%###$*/00,&###
#######$$#######',0012320,'######%*-..*%##########&(('############%(((%##########%*..-*%######$$$%&+0220+%######'((%####
#################%(()*+*(%#########%&&#############################################&&%##############(**(################
########################################################################################################################]],
		},
		sock = {
			form = "sock",
			grow = 0.000,
			low = 0.2614,
			step = 0.02614,
			reach = 0.1416,
			rows = [[
***)(&%###############%'*+-/000/.-+)'$##############%&(*+,,,,,+)(&#################$')+-.0000/.,*(%###############%&()**
1100.,*(%###########$'*-/1356766431/,)&###########%(*,.01233321/-+)&$#############&),/13467765420-*'$###########%(*,.001
9997641/,)&########&*-0369;<>??=<:852/,)%#######%(+.14679:;;;:87520-*'##########%),/258:<>??>=;9630-*&########%(,/146799
AA@?=;852/+'$#####'+/36:=@BDFGFECA?<851.*&#####&*.148;=?ABCCCB@><9630,(%#######&*.158<?ACEGGFDB@=:63/+'######&*.158;=?@A
JIHFDB?;840,('&&&'+/37;?CFILNOOMKHEB>:62.*'&&'(+/36:>ADFHJKLKIHEB@<951-)%##$$%&*.26:>BEHKMOONLIFC?;84/+'####'+/36:>ADFHI
SRPNKHD@<840../..-/37;?DHLPSVWWURNJGC>:62...//./37;?CGJMPRTUSROLIEA=950,**+,,,,.26:>CGJNRUWXVSPLHD@<73/+(&&'+/37;?CGJNPR
[ZXUQMID@<8556765436:>CGLPUY^``[XTOJFB=9545677657;?CGKPTWZ^^[YVRNIEA<8300134544359=BFJOTX[`a^YUQLHC?;62//..-.26;?CHLPTXZ
dc`ZVQLHC?;;=>??=;99=AFJOTX_cfeb^WSMID?;9;=>??><;=BFKOTY_befd`ZVQLHC?:6569;<==;:9;?DIMSW^befc_YUPKFB=9667764359=BFKPUY_c
igc_XTNID@?BDFGFEB@>?CGLQV[afihd`YTOJEA>?BDFGGEC@@CHLRW[bfjkhc_XTOJEA=:;=@BDEDCA>>AEJOTY`dhjfb[WRLHC?<<>??><:9;@DIMSW^bg
kid`YTOJECDHKNONLIEBBEINSX_chkjfaZVQLGDCEHKNOOLIFDFINSX_chlmjfa[VRMHDA@ADGILMLJHECDGLQVZafjkhc_XSNIEBACEGGECA??BFKPUY`di
mjeaZVQMJIJNRUWVSOKIHJMRVZaejmlhc_YTPLJJLORUWVSOLKKNRVZaejnpmhd`ZVRMJGGHJMQTUTROLJJLPTY_chlmjeaZVRMJHHJMOOMJHFFHKOSX^bgk
olhd`ZVSRQRUX[_^YVSQQQTW[adhlpokfb^YVSRRTVY^_^YWTSTUX[adhlqsplhda[WTQOOPRUXZ^[YVTRRSVY^bfkoplhda[WTQPPRUWWURPONORUX^bfjn
splhea_[ZZZ^`ceda_[ZZZ[_bfimqtrokgda_[ZZ^_adfdb`^^^_acfimquwuqmifb_[YXXXZ^`ceda_^ZZ[_adgkortqmifb_[YXYZ^``^ZXXXXY[`cgknr
xuqnkhfedddegjkjhfdddddfhknrvxwtpmkhfeddegiklkigfffghjlorvz|zvrolifdcbbbcegjkkigeddefhkmptwxvrnkhfdcbbdeggecbbbbcdfilpsw
}zwtrpnmlllmoqrqonmlllmnortx{}|zwtrpnmllmoprsrponnnoprtvy|~~~{xurpnlkjjjkmnqrrpomllmnprtwz|}{xtromlkjklmnnmkjjjjklnpruy|
~~~{ywvuttuuvxyxwuutttuuwy{~~~~~~{ywvutuuvxz{zxwwvwwxy{}~~~~~~~|ywutsrrsstvxzzxvuutuvwy{~~~~~~{ywutsrssuvvtssrrrstuwy|~~
~~~~~~~}}}}}~~~~~}}}}}}}~~~~~~~~~~~~~}}}}~~~~~~~~~~~~~~~~~~~~~~~~~}|{{{{{|~~~~~~}}}}~~~~~~~~~~~~~}|{{{{}~}|{{{{{{|}~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~]],
		},
	},
}
