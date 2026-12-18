(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.p1(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.b(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.kf(b)
return new s(c,this)}:function(){if(s===null)s=A.kf(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.kf(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
km(a,b,c,d){return{i:a,p:b,e:c,x:d}},
jj(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.kk==null){A.oH()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.h(A.l9("Return interceptor for "+A.x(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.iI
if(o==null)o=$.iI=A.ji(n)
p=q[o]}if(p!=null)return p
p=A.oN(a)
if(p!=null)return p
if(typeof a=="function")return B.bF
s=Object.getPrototypeOf(a)
if(s==null)return B.aP
if(s===Object.prototype)return B.aP
if(typeof q=="function"){o=$.iI
if(o==null)o=$.iI=A.ji(n)
Object.defineProperty(q,o,{value:B.an,enumerable:false,writable:true,configurable:true})
return B.an}return B.an},
kN(a,b){if(a<0||a>4294967295)throw A.h(A.aD(a,0,4294967295,"length",null))
return J.mQ(new Array(a),b)},
kO(a,b){if(a<0)throw A.h(A.c3("Length must be a non-negative integer: "+a))
return A.b(new Array(a),b.i("u<0>"))},
jX(a,b){if(a<0)throw A.h(A.c3("Length must be a non-negative integer: "+a))
return A.b(new Array(a),b.i("u<0>"))},
mQ(a,b){var s=A.b(a,b.i("u<0>"))
s.$flags=1
return s},
mR(a,b){var s=t.e8
return J.aG(s.a(a),s.a(b))},
kP(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
mS(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.kP(r))break;++b}return b},
mT(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.kP(q))break}return b},
b8(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.bI.prototype
return J.cd.prototype}if(typeof a=="string")return J.bi.prototype
if(a==null)return J.cc.prototype
if(typeof a=="boolean")return J.dm.prototype
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aO.prototype
if(typeof a=="symbol")return J.bL.prototype
if(typeof a=="bigint")return J.bK.prototype
return a}if(a instanceof A.F)return a
return J.jj(a)},
w(a){if(typeof a=="string")return J.bi.prototype
if(a==null)return a
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aO.prototype
if(typeof a=="symbol")return J.bL.prototype
if(typeof a=="bigint")return J.bK.prototype
return a}if(a instanceof A.F)return a
return J.jj(a)},
aa(a){if(a==null)return a
if(Array.isArray(a))return J.u.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aO.prototype
if(typeof a=="symbol")return J.bL.prototype
if(typeof a=="bigint")return J.bK.prototype
return a}if(a instanceof A.F)return a
return J.jj(a)},
oA(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.bI.prototype
return J.cd.prototype}if(a==null)return a
if(!(a instanceof A.F))return J.br.prototype
return a},
oB(a){if(typeof a=="number")return J.bJ.prototype
if(typeof a=="string")return J.bi.prototype
if(a==null)return a
if(!(a instanceof A.F))return J.br.prototype
return a},
oC(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.aO.prototype
if(typeof a=="symbol")return J.bL.prototype
if(typeof a=="bigint")return J.bK.prototype
return a}if(a instanceof A.F)return a
return J.jj(a)},
H(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.b8(a).a9(a,b)},
m5(a){if(typeof a=="number")return-a
return J.oA(a).dK(a)},
z(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.oM(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.w(a).h(a,b)},
ah(a,b,c){return J.aa(a).k(a,b,c)},
kv(a,b){return J.aa(a).G(a,b)},
jR(a,b,c){return J.oC(a).dn(a,b,c)},
m6(a,b){return J.aa(a).bq(a,b)},
aG(a,b){return J.oB(a).K(a,b)},
d1(a,b){return J.w(a).q(a,b)},
d2(a,b){return J.aa(a).I(a,b)},
kw(a,b){return J.aa(a).X(a,b)},
m7(a,b,c,d){return J.aa(a).U(a,b,c,d)},
au(a){return J.aa(a).gp(a)},
Q(a){return J.b8(a).gN(a)},
c2(a){return J.w(a).gC(a)},
eg(a){return J.w(a).ga7(a)},
C(a){return J.aa(a).gv(a)},
kx(a){return J.aa(a).gD(a)},
M(a){return J.w(a).gl(a)},
m8(a){return J.b8(a).gW(a)},
d3(a,b){return J.aa(a).aa(a,b)},
m9(a){return J.aa(a).aR(a)},
aY(a){return J.b8(a).t(a)},
ky(a,b){return J.aa(a).cd(a,b)},
dj:function dj(){},
dm:function dm(){},
cc:function cc(){},
ce:function ce(){},
b0:function b0(){},
dF:function dF(){},
br:function br(){},
aO:function aO(){},
bK:function bK(){},
bL:function bL(){},
u:function u(a){this.$ti=a},
dl:function dl(){},
fQ:function fQ(a){this.$ti=a},
b9:function b9(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bJ:function bJ(){},
bI:function bI(){},
cd:function cd(){},
bi:function bi(){}},A={jY:function jY(){},
jS(a,b,c){if(t.Q.b(a))return new A.cH(a,b.i("@<0>").L(c).i("cH<1,2>"))
return new A.ba(a,b.i("@<0>").L(c).i("ba<1,2>"))},
kS(a){return new A.bM("Field '"+a+"' has been assigned during initialization.")},
mV(a){return new A.bM("Field '"+a+"' has not been initialized.")},
mU(a){return new A.bM("Field '"+a+"' has already been initialized.")},
a0(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
dO(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
b7(a,b,c){return a},
kl(a){var s,r
for(s=$.ap.length,r=0;r<s;++r)if(a===$.ap[r])return!0
return!1},
aE(a,b,c,d){A.ar(b,"start")
if(c!=null){A.ar(c,"end")
if(b>c)A.d_(A.aD(b,0,c,"start",null))}return new A.cy(a,b,c,d.i("cy<0>"))},
l5(a,b,c){var s="count"
if(t.Q.b(a)){A.c4(b,s,t.S)
A.ar(b,s)
return new A.bG(a,b,c.i("bG<0>"))}A.c4(b,s,t.S)
A.ar(b,s)
return new A.aS(a,b,c.i("aS<0>"))},
mK(a,b,c){return new A.bF(a,b,c.i("bF<0>"))},
Z(){return new A.bQ("No element")},
mO(){return new A.bQ("Too few elements")},
aU:function aU(){},
c6:function c6(a,b){this.a=a
this.$ti=b},
ba:function ba(a,b){this.a=a
this.$ti=b},
cH:function cH(a,b){this.a=a
this.$ti=b},
cG:function cG(){},
aK:function aK(a,b){this.a=a
this.$ti=b},
bb:function bb(a,b){this.a=a
this.$ti=b},
eJ:function eJ(a,b){this.a=a
this.b=b},
bM:function bM(a){this.a=a},
ip:function ip(){},
t:function t(){},
P:function P(){},
cy:function cy(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bl:function bl(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bm:function bm(a,b,c){this.a=a
this.b=b
this.$ti=c},
bd:function bd(a,b,c){this.a=a
this.b=b
this.$ti=c},
cj:function cj(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
B:function B(a,b,c){this.a=a
this.b=b
this.$ti=c},
n:function n(a,b,c){this.a=a
this.b=b
this.$ti=c},
a4:function a4(a,b,c){this.a=a
this.b=b
this.$ti=c},
cB:function cB(a,b,c){this.a=a
this.b=b
this.$ti=c},
bq:function bq(a,b,c){var _=this
_.a=a
_.b=b
_.c=!1
_.$ti=c},
aS:function aS(a,b,c){this.a=a
this.b=b
this.$ti=c},
bG:function bG(a,b,c){this.a=a
this.b=b
this.$ti=c},
cw:function cw(a,b,c){this.a=a
this.b=b
this.$ti=c},
c9:function c9(a){this.$ti=a},
ca:function ca(a){this.$ti=a},
bg:function bg(a,b,c){this.a=a
this.b=b
this.$ti=c},
bF:function bF(a,b,c){this.a=a
this.b=b
this.$ti=c},
bh:function bh(a,b,c){var _=this
_.a=a
_.b=b
_.c=-1
_.$ti=c},
ad:function ad(){},
bp:function bp(a,b){this.a=a
this.$ti=b},
cU:function cU(){},
mr(){throw A.h(A.bs("Cannot modify unmodifiable Map"))},
ms(){throw A.h(A.bs("Cannot modify constant Set"))},
lR(a){var s=A.lQ(a)
if(s!=null)return s
return"minified:"+a},
oM(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
x(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.aY(a)
return s},
cs(a){var s,r=$.kZ
if(r==null)r=$.kZ=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
n4(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.h(A.aD(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
dH(a){var s,r,q,p
if(a instanceof A.F)return A.ag(A.aj(a),null)
s=J.b8(a)
if(s===B.bE||s===B.bG||t.ak.b(a)){r=B.ar(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.ag(A.aj(a),null)},
l_(a){var s,r,q
if(a==null||typeof a=="number"||A.kb(a))return J.aY(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.ac)return a.t(0)
if(a instanceof A.ay)return a.di(!0)
s=$.m4()
for(r=0;r<1;++r){q=s[r].fl(a)
if(q!=null)return q}return"Instance of '"+A.dH(a)+"'"},
a8(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.c.dc(s,10)|55296)>>>0,s&1023|56320)}throw A.h(A.aD(a,0,1114111,null,null))},
by(a){throw A.h(A.lD(a))},
a(a,b){if(a==null)J.M(a)
throw A.h(A.ea(a,b))},
ea(a,b){var s,r="index"
if(!A.a9(b))return new A.aH(!0,b,r,null)
s=J.M(a)
if(b<0||b>=s)return A.fP(b,s,a,r)
return A.k3(b,r)},
lD(a){return new A.aH(!0,a,null,null)},
h(a){return A.S(a,new Error())},
S(a,b){var s
if(a==null)a=new A.cD()
b.dartException=a
s=A.p4
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
p4(){return J.aY(this.dartException)},
d_(a,b){throw A.S(a,b==null?new Error():b)},
a2(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.d_(A.nN(a,b,c),s)},
nN(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.cE("'"+s+"': Cannot "+o+" "+l+k+n)},
i(a){throw A.h(A.K(a))},
aT(a){var s,r,q,p,o,n
a=A.oW(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.b([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.iw(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
ix(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
l8(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
jZ(a,b){var s=b==null,r=s?null:b.method
return new A.dp(a,r,s?null:b.receiver)},
jI(a){if(a==null)return new A.hF(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.bB(a,a.dartException)
return A.om(a)},
bB(a,b){if(t.bU.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
om(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.c.dc(r,16)&8191)===10)switch(q){case 438:return A.bB(a,A.jZ(A.x(s)+" (Error "+q+")",null))
case 445:case 5007:A.x(s)
return A.bB(a,new A.cr())}}if(a instanceof TypeError){p=$.lU()
o=$.lV()
n=$.lW()
m=$.lX()
l=$.m_()
k=$.m0()
j=$.lZ()
$.lY()
i=$.m2()
h=$.m1()
g=p.ap(s)
if(g!=null)return A.bB(a,A.jZ(A.v(s),g))
else{g=o.ap(s)
if(g!=null){g.method="call"
return A.bB(a,A.jZ(A.v(s),g))}else if(n.ap(s)!=null||m.ap(s)!=null||l.ap(s)!=null||k.ap(s)!=null||j.ap(s)!=null||m.ap(s)!=null||i.ap(s)!=null||h.ap(s)!=null){A.v(s)
return A.bB(a,new A.cr())}}return A.bB(a,new A.dS(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.cx()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.bB(a,new A.aH(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.cx()
return a},
lK(a){var s
if(a==null)return new A.cO(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.cO(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
ko(a){if(a==null)return J.Q(a)
if(typeof a=="object")return A.cs(a)
return J.Q(a)},
or(a){if(typeof a=="number")return B.j.gN(a)
if(a instanceof A.e5)return A.cs(a)
if(a instanceof A.ay)return a.gN(a)
return A.ko(a)},
lI(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.k(0,a[s],a[r])}return b},
oz(a,b){var s,r=a.length
for(s=0;s<r;++s)b.j(0,a[s])
return b},
nX(a,b,c,d,e,f){t.Z.a(a)
switch(A.d(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.h(new A.iH("Unsupported number of arguments for wrapped closure"))},
cX(a,b){var s=a.$identity
if(!!s)return s
s=A.os(a,b)
a.$identity=s
return s},
os(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.nX)},
mq(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.dN().constructor.prototype):Object.create(new A.bC(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.kJ(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.mm(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.kJ(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
mm(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.h("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.mk)}throw A.h("Error in functionType of tearoff")},
mn(a,b,c,d){var s=A.kH
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
kJ(a,b,c,d){if(c)return A.mp(a,b,d)
return A.mn(b.length,d,a,b)},
mo(a,b,c,d){var s=A.kH,r=A.ml
switch(b?-1:a){case 0:throw A.h(new A.dM("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
mp(a,b,c){var s,r
if($.kF==null)$.kF=A.kE("interceptor")
if($.kG==null)$.kG=A.kE("receiver")
s=b.length
r=A.mo(s,c,a,b)
return r},
kf(a){return A.mq(a)},
mk(a,b){return A.cT(v.typeUniverse,A.aj(a.a),b)},
kH(a){return a.a},
ml(a){return a.b},
kE(a){var s,r,q,p=new A.bC("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.h(A.c3("Field name "+a+" not found."))},
ji(a){return v.getIsolateTag(a)},
pq(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
oN(a){var s,r,q,p,o,n=A.v($.lJ.$1(a)),m=$.jh[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.jn[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.e6($.lC.$2(a,n))
if(q!=null){m=$.jh[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.jn[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.jv(s)
$.jh[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.jn[n]=s
return s}if(p==="-"){o=A.jv(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.lO(a,s)
if(p==="*")throw A.h(A.l9(n))
if(v.leafTags[n]===true){o=A.jv(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.lO(a,s)},
lO(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.km(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
jv(a){return J.km(a,!1,null,!!a.$iak)},
oP(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.jv(s)
else return J.km(s,c,null,null)},
oH(){if(!0===$.kk)return
$.kk=!0
A.oI()},
oI(){var s,r,q,p,o,n,m,l
$.jh=Object.create(null)
$.jn=Object.create(null)
A.oG()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.lP.$1(o)
if(n!=null){m=A.oP(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
oG(){var s,r,q,p,o,n,m=B.aW()
m=A.bY(B.aX,A.bY(B.aY,A.bY(B.as,A.bY(B.as,A.bY(B.aZ,A.bY(B.b_,A.bY(B.b0(B.ar),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.lJ=new A.jk(p)
$.lC=new A.jl(o)
$.lP=new A.jm(n)},
bY(a,b){return a(b)||b},
ou(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
kQ(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.h(A.cb("Illegal RegExp pattern ("+String(o)+")",a))},
ox(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
oW(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
p0(a,b,c){var s,r=b.gcS()
r.lastIndex=0
s=a.replace(r,A.ox(c))
return s},
o9(a){var s=a.h(0,0)
s.toString
return s},
lB(a){return a},
p_(a,b,c,d){var s,r,q,p,o,n,m
if(c==null)c=A.o8()
for(s=b.eI(0,a),s=new A.cF(s.a,s.b,s.c),r=t.cz,q=0,p="";s.m();){o=s.d
if(o==null)o=r.a(o)
n=o.b
m=n.index
p=p+A.x(A.lB(B.e.ab(a,q,m)))+A.x(c.$1(o))
q=m+n[0].length}s=p+A.x(A.lB(B.e.b2(a,q)))
return s.charCodeAt(0)==0?s:s},
a5:function a5(a,b){this.a=a
this.b=b},
bT:function bT(a,b){this.a=a
this.b=b},
bU:function bU(a,b,c){this.a=a
this.b=b
this.c=c},
bD:function bD(){},
c7:function c7(a,b,c){this.a=a
this.b=b
this.$ti=c},
cI:function cI(a,b){this.a=a
this.$ti=b},
aV:function aV(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bf:function bf(a,b){this.a=a
this.$ti=b},
bE:function bE(){},
aL:function aL(a,b,c){this.a=a
this.b=b
this.$ti=c},
aN:function aN(a,b){this.a=a
this.$ti=b},
di:function di(){},
bH:function bH(a,b){this.a=a
this.$ti=b},
cv:function cv(){},
iw:function iw(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
cr:function cr(){},
dp:function dp(a,b,c){this.a=a
this.b=b
this.c=c},
dS:function dS(a){this.a=a},
hF:function hF(a){this.a=a},
cO:function cO(a){this.a=a
this.b=null},
ac:function ac(){},
d9:function d9(){},
da:function da(){},
dP:function dP(){},
dN:function dN(){},
bC:function bC(a,b){this.a=a
this.b=b},
dM:function dM(a){this.a=a},
aP:function aP(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
fR:function fR(a){this.a=a},
fV:function fV(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
al:function al(a,b){this.a=a
this.$ti=b},
ci:function ci(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
am:function am(a,b){this.a=a
this.$ti=b},
bk:function bk(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
cg:function cg(a,b){this.a=a
this.$ti=b},
ch:function ch(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bj:function bj(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
jk:function jk(a){this.a=a},
jl:function jl(a){this.a=a},
jm:function jm(a){this.a=a},
ay:function ay(){},
bw:function bw(){},
bS:function bS(){},
dn:function dn(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
e3:function e3(a){this.b=a},
dU:function dU(a,b,c){this.a=a
this.b=b
this.c=c},
cF:function cF(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
mX(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
aW(a,b,c){if(a>>>0!==a||a>=c)throw A.h(A.ea(b,a))},
bn:function bn(){},
co:function co(){},
iS:function iS(a){this.a=a},
cl:function cl(){},
bN:function bN(){},
cm:function cm(){},
cn:function cn(){},
dv:function dv(){},
dw:function dw(){},
dx:function dx(){},
dy:function dy(){},
dz:function dz(){},
dA:function dA(){},
dB:function dB(){},
cp:function cp(){},
dC:function dC(){},
cJ:function cJ(){},
cK:function cK(){},
cL:function cL(){},
cM:function cM(){},
k5(a,b){var s=b.c
return s==null?b.c=A.cR(a,"kK",[b.x]):s},
l3(a){var s=a.w
if(s===6||s===7)return A.l3(a.x)
return s===11||s===12},
n8(a){return a.as},
X(a){return A.iR(v.typeUniverse,a,!1)},
oK(a,b){var s,r,q,p,o
if(a==null)return null
s=b.y
r=a.Q
if(r==null)r=a.Q=new Map()
q=b.as
p=r.get(q)
if(p!=null)return p
o=A.b6(v.typeUniverse,a.x,s,0)
r.set(q,o)
return o},
b6(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.b6(a1,s,a3,a4)
if(r===s)return a2
return A.li(a1,r,!0)
case 7:s=a2.x
r=A.b6(a1,s,a3,a4)
if(r===s)return a2
return A.lh(a1,r,!0)
case 8:q=a2.y
p=A.bX(a1,q,a3,a4)
if(p===q)return a2
return A.cR(a1,a2.x,p)
case 9:o=a2.x
n=A.b6(a1,o,a3,a4)
m=a2.y
l=A.bX(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.k8(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.bX(a1,j,a3,a4)
if(i===j)return a2
return A.lj(a1,k,i)
case 11:h=a2.x
g=A.b6(a1,h,a3,a4)
f=a2.y
e=A.oj(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.lg(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.bX(a1,d,a3,a4)
o=a2.x
n=A.b6(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.k9(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.h(A.d5("Attempted to substitute unexpected RTI kind "+a0))}},
bX(a,b,c,d){var s,r,q,p,o=b.length,n=A.iT(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.b6(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
ok(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.iT(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.b6(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
oj(a,b,c,d){var s,r=b.a,q=A.bX(a,r,c,d),p=b.b,o=A.bX(a,p,c,d),n=b.c,m=A.ok(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.dY()
s.a=q
s.b=o
s.c=m
return s},
b(a,b){a[v.arrayRti]=b
return a},
je(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.oE(s)
return a.$S()}return null},
oJ(a,b){var s
if(A.l3(b))if(a instanceof A.ac){s=A.je(a)
if(s!=null)return s}return A.aj(a)},
aj(a){if(a instanceof A.F)return A.r(a)
if(Array.isArray(a))return A.l(a)
return A.ka(J.b8(a))},
l(a){var s=a[v.arrayRti],r=t.o
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
r(a){var s=a.$ti
return s!=null?s:A.ka(a)},
ka(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.nV(a,s)},
nV(a,b){var s=a instanceof A.ac?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.nD(v.typeUniverse,s.name)
b.$ccache=r
return r},
oE(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.iR(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
oD(a){return A.aX(A.r(a))},
ki(a){var s=A.je(a)
return A.aX(s==null?A.aj(a):s)},
kd(a){var s
if(a instanceof A.ay)return A.oy(a.$r,a.bR())
s=a instanceof A.ac?A.je(a):null
if(s!=null)return s
if(t.dm.b(a))return J.m8(a).a
if(Array.isArray(a))return A.l(a)
return A.aj(a)},
aX(a){var s=a.r
return s==null?a.r=new A.e5(a):s},
oy(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
if(0>=p)return A.a(q,0)
s=A.cT(v.typeUniverse,A.kd(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.ll(v.typeUniverse,s,A.kd(q[r]))}return A.cT(v.typeUniverse,s,a)},
aA(a){return A.aX(A.iR(v.typeUniverse,a,!1))},
nU(a){var s=this
s.b=A.oh(s)
return s.b(a)},
oh(a){var s,r,q,p,o
if(a===t.K)return A.o2
if(A.bz(a))return A.o6
s=a.w
if(s===6)return A.nS
if(s===1)return A.lz
if(s===7)return A.nY
r=A.og(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.bz)){a.f="$i"+q
if(q==="k")return A.o0
if(a===t.q)return A.o_
return A.o5}}else if(s===10){p=A.ou(a.x,a.y)
o=p==null?A.lz:p
return o==null?A.iV(o):o}return A.nQ},
og(a){if(a.w===8){if(a===t.S)return A.a9
if(a===t.i||a===t.H)return A.o1
if(a===t.N)return A.o4
if(a===t.y)return A.kb}return null},
nT(a){var s=this,r=A.nP
if(A.bz(s))r=A.nH
else if(s===t.K)r=A.iV
else if(A.c0(s)){r=A.nR
if(s===t.h6)r=A.ai
else if(s===t.dk)r=A.e6
else if(s===t.fQ)r=A.lo
else if(s===t.cg)r=A.lr
else if(s===t.cD)r=A.nF
else if(s===t.an)r=A.nG}else if(s===t.S)r=A.d
else if(s===t.N)r=A.v
else if(s===t.y)r=A.a1
else if(s===t.H)r=A.lq
else if(s===t.i)r=A.lp
else if(s===t.q)r=A.iU
s.a=r
return s.a(a)},
nQ(a){var s=this
if(a==null)return A.c0(s)
return A.lL(v.typeUniverse,A.oJ(a,s),s)},
nS(a){if(a==null)return!0
return this.x.b(a)},
o5(a){var s,r=this
if(a==null)return A.c0(r)
s=r.f
if(a instanceof A.F)return!!a[s]
return!!J.b8(a)[s]},
o0(a){var s,r=this
if(a==null)return A.c0(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.F)return!!a[s]
return!!J.b8(a)[s]},
o_(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.F)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
ly(a){if(typeof a=="object"){if(a instanceof A.F)return t.q.b(a)
return!0}if(typeof a=="function")return!0
return!1},
nP(a){var s=this
if(a==null){if(A.c0(s))return a}else if(s.b(a))return a
throw A.S(A.lv(a,s),new Error())},
nR(a){var s=this
if(a==null||s.b(a))return a
throw A.S(A.lv(a,s),new Error())},
lv(a,b){return new A.bV("TypeError: "+A.la(a,A.ag(b,null)))},
oq(a,b,c,d){if(A.lL(v.typeUniverse,a,b))return a
throw A.S(A.nv("The type argument '"+A.ag(a,null)+"' is not a subtype of the type variable bound '"+A.ag(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
la(a,b){return A.dg(a)+": type '"+A.ag(A.kd(a),null)+"' is not a subtype of type '"+b+"'"},
nv(a){return new A.bV("TypeError: "+a)},
at(a,b){return new A.bV("TypeError: "+A.la(a,b))},
nY(a){var s=this
return s.x.b(a)||A.k5(v.typeUniverse,s).b(a)},
o2(a){return a!=null},
iV(a){if(a!=null)return a
throw A.S(A.at(a,"Object"),new Error())},
o6(a){return!0},
nH(a){return a},
lz(a){return!1},
kb(a){return!0===a||!1===a},
a1(a){if(!0===a)return!0
if(!1===a)return!1
throw A.S(A.at(a,"bool"),new Error())},
lo(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.S(A.at(a,"bool?"),new Error())},
lp(a){if(typeof a=="number")return a
throw A.S(A.at(a,"double"),new Error())},
nF(a){if(typeof a=="number")return a
if(a==null)return a
throw A.S(A.at(a,"double?"),new Error())},
a9(a){return typeof a=="number"&&Math.floor(a)===a},
d(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.S(A.at(a,"int"),new Error())},
ai(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.S(A.at(a,"int?"),new Error())},
o1(a){return typeof a=="number"},
lq(a){if(typeof a=="number")return a
throw A.S(A.at(a,"num"),new Error())},
lr(a){if(typeof a=="number")return a
if(a==null)return a
throw A.S(A.at(a,"num?"),new Error())},
o4(a){return typeof a=="string"},
v(a){if(typeof a=="string")return a
throw A.S(A.at(a,"String"),new Error())},
e6(a){if(typeof a=="string")return a
if(a==null)return a
throw A.S(A.at(a,"String?"),new Error())},
iU(a){if(A.ly(a))return a
throw A.S(A.at(a,"JSObject"),new Error())},
nG(a){if(a==null)return a
if(A.ly(a))return a
throw A.S(A.at(a,"JSObject?"),new Error())},
lA(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.ag(a[q],b)
return s},
od(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.lA(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.ag(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
lw(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.b([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.a.j(a4,"T"+(r+q))
for(p=t.V,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.ag(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.ag(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.ag(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.ag(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.ag(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
ag(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.ag(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.ag(a.x,b)+">"
if(l===8){p=A.ol(a.x)
o=a.y
return o.length>0?p+("<"+A.lA(o,b)+">"):p}if(l===10)return A.od(a,b)
if(l===11)return A.lw(a,b,null)
if(l===12)return A.lw(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
ol(a){var s=A.lQ(a)
if(s!=null)return s
return"minified:"+a},
nE(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
nD(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.iR(a,b,!1)
else if(typeof m=="number"){s=m
r=A.cS(a,5,"#")
q=A.iT(s)
for(p=0;p<s;++p)q[p]=r
o=A.cR(a,b,q)
n[b]=o
return o}else return m},
nC(a,b){return A.lm(a.tR,b)},
nB(a,b){return A.lm(a.eT,b)},
iR(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.lk(a,null,b,!1)
r.set(b,s)
return s},
cT(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.lk(a,b,c,!0)
q.set(c,r)
return r},
ll(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.k8(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
lk(a,b,c,d){return A.nr(A.nl(a,b,c,d))},
b5(a,b){b.a=A.nT
b.b=A.nU
return b},
cS(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.ax(null,null)
s.w=b
s.as=c
r=A.b5(a,s)
a.eC.set(c,r)
return r},
li(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.nz(a,b,r,c)
a.eC.set(r,s)
return s},
nz(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.bz(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.c0(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.ax(null,null)
q.w=6
q.x=b
q.as=c
return A.b5(a,q)},
lh(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.nx(a,b,r,c)
a.eC.set(r,s)
return s},
nx(a,b,c,d){var s,r
if(d){s=b.w
if(A.bz(b)||b===t.K)return b
else if(s===1)return A.cR(a,"kK",[b])
else if(b===t.P||b===t.T)return t.eH}r=new A.ax(null,null)
r.w=7
r.x=b
r.as=c
return A.b5(a,r)},
nA(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.ax(null,null)
s.w=13
s.x=b
s.as=q
r=A.b5(a,s)
a.eC.set(q,r)
return r},
cQ(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
nw(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
cR(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.cQ(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.ax(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.b5(a,r)
a.eC.set(p,q)
return q},
k8(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.cQ(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.ax(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.b5(a,o)
a.eC.set(q,n)
return n},
lj(a,b,c){var s,r,q="+"+(b+"("+A.cQ(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.ax(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.b5(a,s)
a.eC.set(q,r)
return r},
lg(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.cQ(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.cQ(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.nw(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.ax(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.b5(a,p)
a.eC.set(r,o)
return o},
k9(a,b,c,d){var s,r=b.as+("<"+A.cQ(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.ny(a,b,c,r,d)
a.eC.set(r,s)
return s},
ny(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.iT(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.b6(a,b,r,0)
m=A.bX(a,c,r,0)
return A.k9(a,n,m,c!==m)}}l=new A.ax(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.b5(a,l)},
nl(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
nr(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.nn(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.ld(a,r,l,k,!1)
else if(q===46)r=A.ld(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.bv(a.u,a.e,k.pop()))
break
case 94:k.push(A.nA(a.u,k.pop()))
break
case 35:k.push(A.cS(a.u,5,"#"))
break
case 64:k.push(A.cS(a.u,2,"@"))
break
case 126:k.push(A.cS(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.np(a,k)
break
case 38:A.no(a,k)
break
case 63:p=a.u
k.push(A.li(p,A.bv(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.lh(p,A.bv(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.nm(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.le(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.ns(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.bv(a.u,a.e,m)},
nn(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
ld(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.nE(s,o.x)[p]
if(n==null)A.d_('No "'+p+'" in "'+A.n8(o)+'"')
d.push(A.cT(s,o,n))}else d.push(p)
return m},
np(a,b){var s,r=a.u,q=A.lc(a,b),p=b.pop()
if(typeof p=="string")b.push(A.cR(r,p,q))
else{s=A.bv(r,a.e,p)
switch(s.w){case 11:b.push(A.k9(r,s,q,a.n))
break
default:b.push(A.k8(r,s,q))
break}}},
nm(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.lc(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.bv(p,a.e,o)
q=new A.dY()
q.a=s
q.b=n
q.c=m
b.push(A.lg(p,r,q))
return
case-4:b.push(A.lj(p,b.pop(),s))
return
default:throw A.h(A.d5("Unexpected state under `()`: "+A.x(o)))}},
no(a,b){var s=b.pop()
if(0===s){b.push(A.cS(a.u,1,"0&"))
return}if(1===s){b.push(A.cS(a.u,4,"1&"))
return}throw A.h(A.d5("Unexpected extended operation "+A.x(s)))},
lc(a,b){var s=b.splice(a.p)
A.le(a.u,a.e,s)
a.p=b.pop()
return s},
bv(a,b,c){if(typeof c=="string")return A.cR(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.nq(a,b,c)}else return c},
le(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.bv(a,b,c[s])},
ns(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.bv(a,b,c[s])},
nq(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.h(A.d5("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.h(A.d5("Bad index "+c+" for "+b.t(0)))},
lL(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.W(a,b,null,c,null)
r.set(c,s)}return s},
W(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.bz(d))return!0
s=b.w
if(s===4)return!0
if(A.bz(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.W(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.W(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.W(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.W(a,b.x,c,d,e))return!1
return A.W(a,A.k5(a,b),c,d,e)}if(s===6)return A.W(a,p,c,d,e)&&A.W(a,b.x,c,d,e)
if(q===7){if(A.W(a,b,c,d.x,e))return!0
return A.W(a,b,c,A.k5(a,d),e)}if(q===6)return A.W(a,b,c,p,e)||A.W(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.gT)return!0
if(q===12){if(b===t.D)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.W(a,j,c,i,e)||!A.W(a,i,e,j,c))return!1}return A.lx(a,b.x,c,d.x,e)}if(q===11){if(b===t.D)return!0
if(p)return!1
return A.lx(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.nZ(a,b,c,d,e)}if(o&&q===10)return A.o3(a,b,c,d,e)
return!1},
lx(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.W(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.W(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.W(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.W(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.W(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
nZ(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.cT(a,b,r[o])
return A.ln(a,p,null,c,d.y,e)}return A.ln(a,b.y,null,c,d.y,e)},
ln(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.W(a,b[s],d,e[s],f))return!1
return!0},
o3(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.W(a,r[s],c,q[s],e))return!1
return!0},
c0(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.bz(a))if(s!==6)r=s===7&&A.c0(a.x)
return r},
bz(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.V},
lm(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
iT(a){return a>0?new Array(a):v.typeUniverse.sEA},
ax:function ax(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
dY:function dY(){this.c=this.b=this.a=null},
e5:function e5(a){this.a=a},
dX:function dX(){},
bV:function bV(a){this.a=a},
nf(){var s,r,q
if(self.scheduleImmediate!=null)return A.on()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.cX(new A.iE(s),1)).observe(r,{childList:true})
return new A.iD(s,r,q)}else if(self.setImmediate!=null)return A.oo()
return A.op()},
ng(a){self.scheduleImmediate(A.cX(new A.iF(t.M.a(a)),0))},
nh(a){self.setImmediate(A.cX(new A.iG(t.M.a(a)),0))},
ni(a){t.M.a(a)
A.nt(0,a)},
nt(a,b){var s=new A.cP()
s.dX(a,b)
return s},
nu(a,b){var s=new A.cP()
s.dY(a,b)
return s},
lf(a,b,c){return 0},
oa(){var s,r
for(s=$.bW;s!=null;s=$.bW){$.cW=null
r=s.b
$.bW=r
if(r==null)$.cV=null
s.a.$0()}},
oi(){$.kc=!0
try{A.oa()}finally{$.cW=null
$.kc=!1
if($.bW!=null)$.ku().$1(A.lE())}},
of(a){var s,r,q,p,o,n=$.bW
if(n==null){s=new A.dV(a)
r=$.cV
if(r==null){$.bW=$.cV=s
if(!$.kc)$.ku().$1(A.lE())}else $.cV=r.b=s
$.cW=$.cV
return}q=new A.dV(a)
p=$.cW
if(p==null){q.b=n
$.bW=$.cW=q}else{o=p.b
q.b=o
$.cW=p.b=q
if(o==null)$.cV=q}},
na(a,b){var s=$.bt
if(s===B.a3)return s.cu(s,a,t.F.a(b))
return s.cu(s,a,t.F.a(s.eM(b,t.aF)))},
oe(a,b){A.of(new A.j0(a,b))},
iE:function iE(a){this.a=a},
iD:function iD(a,b,c){this.a=a
this.b=b
this.c=c},
iF:function iF(a){this.a=a},
iG:function iG(a){this.a=a},
cP:function cP(){this.c=0},
iQ:function iQ(a,b){this.a=a
this.b=b},
iP:function iP(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
az:function az(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
bx:function bx(a,b){this.a=a
this.$ti=b},
dV:function dV(a){this.a=a
this.b=null},
iA:function iA(){},
iC:function iC(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iB:function iB(a,b,c){this.a=a
this.b=b
this.c=c},
j0:function j0(a,b){this.a=a
this.b=b},
q(a,b,c){return b.i("@<0>").L(c).i("k_<1,2>").a(A.lI(a,new A.aP(b.i("@<0>").L(c).i("aP<1,2>"))))},
D(a,b){return new A.aP(a.i("@<0>").L(b).i("aP<1,2>"))},
fW(a){return new A.aF(a.i("aF<0>"))},
E(a){return new A.aF(a.i("aF<0>"))},
ae(a,b){return b.i("kT<0>").a(A.oz(a,new A.aF(b.i("aF<0>"))))},
k7(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
lb(a,b,c){var s=new A.bu(a,b,c.i("bu<0>"))
s.c=a.e
return s},
dk(a,b){var s=a.gv(a)
if(s.m())return s.gn()
return null},
aB(a,b){var s,r,q=A.fW(b)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.i)(a),++r)q.j(0,b.a(a[r]))
return q},
dr(a,b){var s=A.fW(b)
s.E(0,a)
return s},
k0(a){var s,r
if(A.kl(a))return"{...}"
s=new A.bR("")
try{r={}
B.a.j($.ap,a)
s.a+="{"
r.a=!0
a.a2(0,new A.fX(r,s))
s.a+="}"}finally{if(0>=$.ap.length)return A.a($.ap,-1)
$.ap.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
aF:function aF(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
e2:function e2(a){this.a=a
this.c=this.b=null},
bu:function bu(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
y:function y(){},
N:function N(){},
fX:function fX(a,b){this.a=a
this.b=b},
aR:function aR(){},
cN:function cN(){},
oc(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.jI(r)
q=A.cb(String(s),null)
throw A.h(q)}q=A.iZ(p)
return q},
iZ(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.e0(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.iZ(a[s])
return a},
kR(a,b,c){return new A.cf(a,b)},
nL(a){return a.a3()},
nj(a,b){return new A.iJ(a,[],A.ot())},
nk(a,b,c){var s,r=new A.bR(""),q=A.nj(r,b)
q.bA(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
e0:function e0(a,b){this.a=a
this.b=b
this.c=null},
e1:function e1(a){this.a=a},
db:function db(){},
dd:function dd(){},
cf:function cf(a,b){this.a=a
this.b=b},
dq:function dq(a,b){this.a=a
this.b=b},
fS:function fS(){},
fU:function fU(a){this.b=a},
fT:function fT(a){this.a=a},
iK:function iK(){},
iL:function iL(a,b){this.a=a
this.b=b},
iJ:function iJ(a,b,c){this.c=a
this.a=b
this.b=c},
cZ(a,b,c){var s
A.v(a)
A.ai(c)
t.ck.a(b)
s=A.n4(a,c)
if(s!=null)return s
if(b!=null)return b.$1(a)
throw A.h(A.cb(a,null))},
mu(a,b){a=A.S(a,new Error())
if(a==null)a=A.iV(a)
a.stack=b.t(0)
throw a},
a7(a,b,c,d){var s,r=c?J.kO(a,d):J.kN(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
mW(a,b,c){var s,r,q=A.b([],c.i("u<0>"))
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.i)(a),++r)B.a.j(q,c.a(a[r]))
q.$flags=1
return q},
m(a,b){var s,r
if(Array.isArray(a))return A.b(a.slice(0),b.i("u<0>"))
s=A.b([],b.i("u<0>"))
for(r=J.C(a);r.m();)B.a.j(s,r.gn())
return s},
l1(a,b,c){return new A.dn(a,A.kQ(a,!1,b,c,!1,""))},
l7(a,b,c){var s=J.C(b)
if(!s.m())return a
if(c.length===0){do a+=A.x(s.gn())
while(s.m())}else{a+=A.x(s.gn())
while(s.m())a=a+c+A.x(s.gn())}return a},
b_(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.h(A.ma(b,"name","No enum value with that name"))},
dg(a){if(typeof a=="number"||A.kb(a)||a==null)return J.aY(a)
if(typeof a=="string")return JSON.stringify(a)
return A.l_(a)},
mv(a,b){A.b7(a,"error",t.K)
A.b7(b,"stackTrace",t.l)
A.mu(a,b)},
d5(a){return new A.d4(a)},
c3(a){return new A.aH(!1,null,null,a)},
ma(a,b,c){return new A.aH(!0,a,b,c)},
c4(a,b,c){return a},
l0(a){var s=null
return new A.bP(s,s,!1,s,s,a)},
k3(a,b){return new A.bP(null,null,!0,a,b,"Value not in range")},
aD(a,b,c,d,e){return new A.bP(b,c,!0,a,d,"Invalid value")},
n5(a,b,c,d){if(a<b||a>c)throw A.h(A.aD(a,b,c,d,null))
return a},
k4(a,b,c){if(0>a||a>c)throw A.h(A.aD(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.h(A.aD(b,a,c,"end",null))
return b}return c},
ar(a,b){if(a<0)throw A.h(A.aD(a,0,null,b,null))
return a},
fP(a,b,c,d){return new A.dh(b,!0,a,d,"Index out of range")},
bs(a){return new A.cE(a)},
l9(a){return new A.dR(a)},
k6(a){return new A.bQ(a)},
K(a){return new A.dc(a)},
cb(a,b){return new A.eZ(a,b)},
mP(a,b,c){var s,r
if(A.kl(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.b([],t.s)
B.a.j($.ap,a)
try{A.o7(a,s)}finally{if(0>=$.ap.length)return A.a($.ap,-1)
$.ap.pop()}r=A.l7(b,t.hf.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
jW(a,b,c){var s,r
if(A.kl(a))return b+"..."+c
s=new A.bR(b)
B.a.j($.ap,a)
try{r=s
r.a=A.l7(r.a,a,", ")}finally{if(0>=$.ap.length)return A.a($.ap,-1)
$.ap.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
o7(a,b){var s,r,q,p,o,n,m,l=a.gv(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.m())return
s=A.x(l.gn())
B.a.j(b,s)
k+=s.length+2;++j}if(!l.m()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gn();++j
if(!l.m()){if(j<=4){B.a.j(b,A.x(p))
return}r=A.x(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gn();++j
for(;l.m();p=o,o=n){n=l.gn();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.a.j(b,"...")
return}}q=A.x(p)
r=A.x(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.a.j(b,m)
B.a.j(b,q)
B.a.j(b,r)},
kU(a,b,c,d,e){return new A.bb(a,b.i("@<0>").L(c).L(d).L(e).i("bb<1,2,3,4>"))},
hG(a,b,c,d,e,f){var s
if(B.i===c){s=J.Q(a)
b=J.Q(b)
return A.dO(A.a0(A.a0($.d0(),s),b))}if(B.i===d){s=J.Q(a)
b=J.Q(b)
c=J.Q(c)
return A.dO(A.a0(A.a0(A.a0($.d0(),s),b),c))}if(B.i===e){s=J.Q(a)
b=J.Q(b)
c=J.Q(c)
d=J.Q(d)
return A.dO(A.a0(A.a0(A.a0(A.a0($.d0(),s),b),c),d))}if(B.i===f){s=J.Q(a)
b=J.Q(b)
c=J.Q(c)
d=J.Q(d)
e=J.Q(e)
return A.dO(A.a0(A.a0(A.a0(A.a0(A.a0($.d0(),s),b),c),d),e))}s=J.Q(a)
b=J.Q(b)
c=J.Q(c)
d=J.Q(d)
e=J.Q(e)
f=J.Q(f)
f=A.dO(A.a0(A.a0(A.a0(A.a0(A.a0(A.a0($.d0(),s),b),c),d),e),f))
return f},
bc:function bc(a){this.a=a},
dW:function dW(){},
L:function L(){},
d4:function d4(a){this.a=a},
cD:function cD(){},
aH:function aH(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bP:function bP(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
dh:function dh(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
cE:function cE(a){this.a=a},
dR:function dR(a){this.a=a},
bQ:function bQ(a){this.a=a},
dc:function dc(a){this.a=a},
dE:function dE(){},
cx:function cx(){},
iH:function iH(a){this.a=a},
eZ:function eZ(a,b){this.a=a
this.b=b},
e:function e(){},
b1:function b1(a,b,c){this.a=a
this.b=b
this.$ti=c},
aw:function aw(){},
F:function F(){},
bR:function bR(a){this.a=a},
lM(a,b,c){A.oq(c,t.H,"T","max")
return Math.max(c.a(a),c.a(b))},
dZ:function dZ(){},
e_:function e_(a){this.a=a},
ov(a){return a<=0?-1:B.c.u(a-1,2)},
ow(){var s,r,q,p,o,n,m,l=A.b([],t.p)
for(s=t.t,r=0;r<10;++r){q=A.b([],s)
for(p=r>5,o=r<4,n=0;n<10;++n){if((r+n&1)===0)m=0
else if(o)m=2
else m=p?1:0
q.push(m)}l.push(q)}return l},
e9(a,b){var s,r,q,p,o,n,m,l,k,j=t.x,i=A.b([],j),h=A.b([],j)
for(s=t.t,r=0;r<10;++r)for(q=r*10,p=0;p<10;++p){if(!(r<a.length))return A.a(a,r)
o=J.z(a[r],p)
if((o<=0?-1:B.c.u(o-1,2))!==b)continue
n=o>=3
A.lu(a,r,p,b,n,A.b([q+p],s),B.K,i)
if(i.length===0)B.a.E(h,A.nK(a,r,p,b,n))}if(i.length===0)return h
m=B.a.U(i,0,new A.jg(),t.S)
j=A.b([],j)
for(s=i.length,l=0;l<i.length;i.length===s||(0,A.i)(i),++l){k=i[l]
if(J.M(k.b)===m)j.push(k)}return j},
nK(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=A.b([],t.x),i=d===0?-1:1
for(s=!e,r=b*10+c,q=t.t,p=0;p<4;++p){o=B.aH[p]
n=o.a
m=o.b
if(s&&n!==i)continue
l=b+n
k=c+m
for(;;){if(l>=0&&l<10&&k>=0&&k<10){if(!(l>=0&&l<a.length))return A.a(a,l)
o=J.z(a[l],k)===0}else o=!1
if(!o)break
B.a.j(j,new A.bT(A.b([r,l*10+k],q),B.K))
if(s)break
l+=n
k+=m}}return j},
lu(a,b,a0,a1,a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=B.a.gp(a3),c=new A.j_(a,d)
for(s=t.S,r=1-a1,q=!1,p=0;p<4;++p){o=B.aH[p]
n=o.a
m=o.b
l=b+n
k=a0+m
if(a2)for(;;){if(!(l>=0&&l<10&&k>=0&&k<10&&c.$2(l,k)))break
l+=n
k+=m}o=!0
if(l>=0&&l<10&&k>=0&&k<10){j=l*10+k
if(!B.a.q(a4,j)){if(!(l>=0&&l<a.length))return A.a(a,l)
o=J.z(a[l],k)
o=(o<=0?-1:B.c.u(o-1,2))!==r||j===d}}if(o)continue
i=l*10+k
h=l+n
g=k+m
o=!a2
f=!0
for(;;){if(!(h>=0&&h<10&&g>=0&&g<10&&c.$2(h,g)))break
j=A.m(a3,s)
j.push(h*10+g)
e=A.m(a4,s)
e.push(i)
A.lu(a,h,g,a1,a2,j,e,a5)
if(o){q=f
break}h+=n
g+=m
q=f}}if(!q&&a4.length!==0)B.a.j(a5,new A.bT(a3,a4))},
kh(a,b){var s,r,q,p,o=b.a,n=J.aa(o),m=n.gp(o),l=n.gD(o)
o=B.c.O(m,10)
if(!(o>=0&&o<a.length))return A.a(a,o)
n=a[o]
s=B.c.u(m,10)
r=J.z(n,s)
if(!(o<a.length))return A.a(a,o)
J.ah(a[o],s,0)
for(o=J.C(b.b);o.m();){n=o.gn()
s=B.c.O(n,10)
if(!(s>=0&&s<a.length))return A.a(a,s)
J.ah(a[s],B.c.u(n,10),0)}q=A.ov(r)
p=B.c.O(l,10)
if(r<3)o=p===(q===0?0:9)
else o=!1
if(o)r+=2
if(!(p>=0&&p<a.length))return A.a(a,p)
J.ah(a[p],B.c.u(l,10),r)},
lH(a,b){var s,r,q,p,o
for(s=a.length,r=0,q=0;q<a.length;a.length===s||(0,A.i)(a),++q)for(p=J.C(a[q]);p.m();){o=p.gn()
if((o<=0?-1:B.c.u(o-1,2))===b)r+=o>=3?3:1}return r},
oY(){var s,r,q,p=A.b([],t.p)
for(s=t.S,r=0;r<8;++r)p.push(A.a7(8,0,!1,s))
s=p.length
if(3>=s)return A.a(p,3)
q=p[3]
if(4>=s)return A.a(p,4)
J.ah(p[4],4,2)
J.ah(q,3,2)
q=p.length
if(3>=q)return A.a(p,3)
s=p[3]
if(4>=q)return A.a(p,4)
J.ah(p[4],3,1)
J.ah(s,4,1)
return p},
jF(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h=!0
if(b>=0)if(b<8)if(c>=0)if(c<8){if(!(b>=0&&b<a.length))return A.a(a,b)
h=J.z(a[b],c)!==0}if(h)return B.K
h=t.t
s=A.b([],h)
for(r=3-d,q=-1;q<=1;++q)for(p=b+q,o=q===0,n=-1;n<=1;++n){if(o&&n===0)continue
m=A.b([],h)
l=c+n
k=p
for(;;){j=k>=0
i=!1
if(j)if(k<8)if(l>=0)if(l<8){if(!(k<a.length))return A.a(a,k)
i=J.z(a[k],l)===r}if(!i)break
B.a.j(m,k*8+l)
k+=q
l+=n}i=!1
if(m.length!==0)if(j)if(k<8)if(l>=0)if(l<8){if(!(k<a.length))return A.a(a,k)
j=J.z(a[k],l)===d}else j=i
else j=i
else j=i
else j=i
else j=i
if(j)B.a.E(s,m)}return s},
ee(a,b){var s,r=A.b([],t.t)
for(s=0;s<64;++s)if(A.jF(a,B.c.O(s,8),B.c.u(s,8),b).length!==0)r.push(s)
return r},
ed(a,b){return B.a.U(a,0,new A.jE(b),t.S)},
oT(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f
if(!(b>=0&&b<a.length))return A.a(a,b)
s=J.z(a[b],c)
if(s===0)return B.K
for(r=b*15+c,q=t.t,p=0;p<4;++p){o=B.W[p]
n=o.a
m=o.b
l=A.b([r],q)
for(k=0;k<2;++k){j=B.ac[k]
o=n*j
i=b+o
h=m*j
g=c+h
for(;;){f=!1
if(i>=0)if(i<15)if(g>=0)if(g<15){if(!(i<a.length))return A.a(a,i)
f=J.z(a[i],g)===s}if(!f)break
B.a.j(l,i*15+g)
i+=o
g+=h}}if(l.length>=5){B.a.cg(l)
return l}}return B.K},
lN(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c
for(s=t.t,r=a.a,q=t.S;;){p=A.a7(100,0,!1,q)
o=!0
n=0
for(;;){if(!(n<5&&o))break
m=n+1
o=!1
l=0
for(;;){if(!(l<200&&!o))break
if(!(n<5))return A.a(B.ad,n)
k=B.ad[n]
crypto.getRandomValues(J.jR(B.ah.gc4(r),0,1))
j=(r.getUint8(0)&1)===1
i=a.B(j?10-k+1:10)
h=a.B(j?10:10-k+1)
g=A.b([],s)
for(f=0;f<k;++f){e=j?f:0
d=j?0:f
g.push((i+e)*10+h+d)}if(B.a.X(g,new A.jC(p))){for(e=g.length,c=0;c<g.length;g.length===e||(0,A.i)(g),++c)B.a.k(p,g[c],m)
o=!0}++l}n=m}if(o)return p}},
ob(a,b){var s,r,q,p,o,n,m,l,k,j=B.c.O(b,10),i=B.c.u(b,10)
for(s=j-1,r=j+1,q=i-1,p=i+1;s<=r;++s)for(o=s>=0,n=s<10,m=s*10,l=q;l<=p;++l){k=!1
if(o)if(n)if(l>=0)if(l<10){k=m+l
if(!(k>=0&&k<100))return A.a(a,k)
k=a[k]!==0}if(k)return!1}return!0},
oU(a){return J.kv(a,new A.jB())},
oV(a){var s,r,q,p=A.b([],t.t)
for(s=J.aa(a),r=s.gv(a);r.m();){q=r.gn()
if(q<10)q=0
else if(q===10)q=10
else q=!s.q(a,q-10)?q:20
p.push(q)}return p},
kr(a,b){var s,r,q,p,o,n,m,l,k
if(a.length!==5||B.a.G(a,new A.jK()))return 0
s=t.S
r=A.a7(7,0,!1,s)
for(q=a.length,p=0;p<a.length;a.length===q||(0,A.i)(a),++p){o=a[p]
if(!(o>=0&&o<7))return A.a(r,o)
B.a.k(r,o,r[o]+1)}n=B.a.U(a,0,new A.jL(),s)
m=B.a.ag(r,B.a2)
l=new A.jO(r)
k=new A.jM(r)
A:{if(b<6){s=b+1
if(!(s>=0))return A.a(r,s)
s=r[s]*s
break A}if(6===b){s=l.$1(3)
break A}if(7===b){s=l.$1(4)
break A}if(8===b){s=B.a.q(r,3)&&B.a.q(r,2)?25:0
break A}if(9===b){s=k.$1(B.ab)||k.$1(B.bL)||k.$1(B.bM)?30:0
break A}if(10===b){s=k.$1(B.bT)||k.$1(B.bP)?40:0
break A}if(11===b){s=m===5?50:0
break A}s=n
break A}return s},
ks(a){var s,r,q=A.b([],t.t)
for(s=J.w(a),r=0;r<6;++r)q.push(Math.max(0,s.h(a,r)))
return B.a.U(q,0,new A.jQ(),t.S)},
p5(a){var s,r,q=A.ks(a),p=q>=63?35:0,o=A.b([],t.t)
for(s=J.w(a),r=6;r<s.gl(a);++r)o.push(Math.max(0,s.h(a,r)))
return q+p+B.a.U(o,0,new A.jP(),t.S)},
jJ(a,b){var s,r,q,p,o,n,m,l
for(s=J.w(a),r=-1,q=4293918720,p=0;p<13;++p){if(s.h(a,p)>=0)continue
o=A.kr(b,p)
n=B.aa[p]
m=p<6&&o>=(p+1)*3?12:0
l=o*4-n*3+m
if(l>q){q=l
r=p}}return r},
jg:function jg(){},
j_:function j_(a,b){this.a=a
this.b=b},
jE:function jE(a){this.a=a},
jD:function jD(a){this.a=a},
jC:function jC(a){this.a=a},
jB:function jB(){},
jK:function jK(){},
jL:function jL(){},
jO:function jO(a){this.a=a},
jM:function jM(a){this.a=a},
jN:function jN(a){this.a=a},
jQ:function jQ(){},
jP:function jP(){},
mj(a){var s,r,q,p=t.S,o=A.E(p)
for(s=a.d,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)o.j(0,s[q].a)
for(s=a.f,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)o.j(0,s[q].a)
for(s=a.r,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)o.E(0,B.a.dA(s[q],new A.eG(),p))
p=A.j9(a.b)
s=A.l(p)
r=s.i("n<1>")
p=A.m(new A.n(p,s.i("j(1)").a(new A.eH(o)),r),r.i("e.E"))
return p},
mi(a,b){var s,r,q,p,o,n,m,l,k,j=a.b,i=j.length
if(!(b>=0&&b<i))return A.a(j,b)
s=j[b]
r=s.d
if(r>0)return 14+(i-r)*3
for(r=a.a.id,q=s.b,p=99,o=0,n=0,m=0;m<i;++m){if(m!==b){l=j[m]
l=!(l.d===0&&l.e===0)}else l=!0
if(l)continue
if(r&&j[m].b===q)continue
l=j[m].c.length
p=Math.min(p,l)
o+=l;++n}j=s.c
i=A.l(j)
k=new A.n(j,i.i("j(1)").a(new A.et()),i.i("n<1>")).gl(0)
i=s.c.length
j=n===0?0:o/n*0.5+Math.min(p,6)*0.5
return-1.6*i+j+k*0.35},
mc(a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=t.p,a=A.b([],b)
for(s=a1.R8,r=s.length,q=t.S,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=A.m(s[p],q)
a.push(o)}n=a1.a
m=A.e9(a,n)
B.a.R(m,new A.eq())
if(m.length===1||a0.S(30,8,0,0)){b=a0.b.B(m.length)
if(!(b>=0&&b<m.length))return A.a(m,b)
return A.q(["a","move","path",m[b].a],t.N,t.z)}s=a0.a.a
if(!(s<4))return A.a(B.ab,s)
l=B.ab[s]
k=B.a.gp(m)
for(s=m.length,r=1-n,o=l-1,j=a0.b,i=3221225472,p=0;p<m.length;m.length===s||(0,A.i)(m),++p){h=m[p]
g=A.b([],b)
for(f=a.length,e=0;e<a.length;a.length===f||(0,A.i)(a),++e){d=A.m(a[e],q)
g.push(d)}A.kh(g,h)
c=-A.kz(a0,g,r,o,-1073741824,1073741824)+B.j.aM((j.af()-0.5)*a0.gan()*1.6*4)
if(c>i){i=c
k=h}}return A.q(["a","move","path",k.a],t.N,t.z)},
kz(a,b,c,d,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=A.e9(b,c),e=f.length
if(e===0)return-1048576-d
if(d<=0)return A.mb(a,b,c)
for(s=1-c,r=d-1,q=-a1,p=t.S,o=t.p,n=3221225472,m=0;m<f.length;f.length===e||(0,A.i)(f),++m){l=f[m]
k=A.b([],o)
for(j=b.length,i=0;i<b.length;b.length===j||(0,A.i)(b),++i){h=A.m(b[i],p)
k.push(h)}A.kh(k,l)
g=-A.kz(a,k,s,r,q,-a0)
if(g>n)n=g
if(n>a0)a0=n
if(a0>=a1)break}return n},
mb(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h
for(s=b.length,r=0,q=0;q<10;++q)for(p=9-q,o=q>=3,n=q<=6,m=0;m<10;++m){if(!(q<s))return A.a(b,q)
l=b[q]
if(!(m<l.length))return A.a(l,m)
k=l[m]
j=k<=0?-1:B.c.u(k-1,2)
if(j<0)continue
l=k>=3
i=l?320:100
if(!l){h=j===0?p:q
l=h===0?6:0
i+=h*4+l}if(m>=3&&m<=6&&o&&n)i+=6
r+=j===c?i:-i}return r},
mg(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=A.b([],t.p)
for(s=b.R8,r=s.length,q=t.S,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=A.m(s[p],q)
g.push(o)}n=b.a+1
m=A.ee(g,n)
if(m.length===1||a.S(35,10,0,0)){g=a.b.B(m.length)
if(!(g>=0&&g<m.length))return A.a(m,g)
return A.q(["a","drop","k",m[g]],t.N,t.z)}s=a.a.a
if(!(s<4))return A.a(B.aB,s)
l=B.aB[s]
k=B.a.gp(m)
for(s=m.length,r=3-n,q=l-1,o=a.b,j=3221225472,p=0;p<m.length;m.length===s||(0,A.i)(m),++p){i=m[p]
h=-A.kC(a,A.kB(a,g,i,n),r,q,-1073741824,1073741824)+B.j.aM((o.af()-0.5)*a.gan()*1.6*3)
if(h>j){j=h
k=i}}return A.q(["a","drop","k",k],t.N,t.z)},
kB(a,b,c,d){var s,r,q,p,o,n,m,l=A.b([],t.p)
for(s=b.length,r=t.S,q=0;q<b.length;b.length===s||(0,A.i)(b),++q){p=A.m(b[q],r)
l.push(p)}for(s=B.c.O(c,8),r=B.c.u(c,8),p=A.jF(l,s,r,d),o=p.length,q=0;q<p.length;p.length===o||(0,A.i)(p),++q){n=p[q]
m=B.c.O(n,8)
if(!(m>=0&&m<l.length))return A.a(l,m)
B.a.k(l[m],B.c.u(n,8),d)}if(!(s>=0&&s<l.length))return A.a(l,s)
B.a.k(l[s],r,d)
return l},
kC(a,b,c,d,e,f){var s,r,q,p,o,n,m,l=A.ee(b,c)
if(d<=0||l.length===0)return A.mf(a,b,c,l.length)
for(s=l.length,r=3-c,q=d-1,p=-f,o=3221225472,n=0;n<l.length;l.length===s||(0,A.i)(l),++n){m=-A.kC(a,A.kB(a,b,l[n],c),r,q,p,-e)
if(m>o)o=m
if(o>e)e=o
if(e>=f)break}return o},
mf(a,b,c,d){var s,r,q,p,o,n,m,l
for(s=3-c,r=b.length,q=0,p=0,o=0;o<64;++o){n=B.c.O(o,8)
if(!(n<r))return A.a(b,n)
n=b[n]
m=B.c.u(o,8)
if(!(m<n.length))return A.a(n,m)
l=n[m]
if(l===0)++p
if(l===c)q+=B.aJ[o]
if(l===s)q-=B.aJ[o]}if(p<10)q+=(A.ed(b,c)-A.ed(b,s))*12
return q+d*6},
md(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=b.R8,f=b.a+1
if(a.S(25,6,0,0))return A.q(["a","drop","k",A.kn(g,a.b)],t.N,t.z)
for(s=a.a.a,r=a.b,q=3-f,p=-1,o=-1,n=0;n<15;++n)for(m=n*15,l=0;l<15;++l){if(!(n<g.length))return A.a(g,n)
k=g[n]
if(!(l<k.length))return A.a(k,l)
if(k[l]!==0)continue
j=A.kA(a,g,n,l,f)
i=A.kA(a,g,n,l,q)
if(j===0&&i===0)continue
if(!(s<4))return A.a(B.aG,s)
h=j*1.1+i*B.aG[s]+r.af()*a.gan()
if(h>o){p=m+l
o=h}}return A.q(["a","drop","k",p<0?A.kn(g,r):p],t.N,t.z)},
kA(a,b,c,d,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
for(s=b.length,r=0,q=0;q<4;++q){p=B.W[q]
o=p.a
n=p.b
for(m=1,l=0,k=0;k<2;++k){j=B.ac[k]
p=o*j
i=c+p
h=n*j
g=d+h
for(;;){f=i>=0
e=!1
if(f)if(i<15)if(g>=0)if(g<15){if(!(i<s))return A.a(b,i)
e=b[i]
if(!(g<e.length))return A.a(e,g)
e=e[g]===a0}if(!e)break;++m
i+=p
g+=h}p=!1
if(f)if(i<15)if(g>=0)if(g<15){if(!(i<s))return A.a(b,i)
p=b[i]
if(!(g<p.length))return A.a(p,g)
p=p[g]===0}if(p)++l}if(m>=5)r+=1e5
else if(l>0){if(!(m>=0))return A.a(B.aK,m)
p=B.aK[m]
r+=p*(l===2?4:1)}}return r},
me(a7,a8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=a8.R8,a6=1-a8.a
if(!(a6>=0&&a6<a5.length))return A.a(a5,a6)
s=a5[a6]
a6=t.t
a5=A.b([],a6)
for(r=0;r<100;++r){if(!(r<s.length))return A.a(s,r)
if(s[r]===0)a5.push(r)}if(a7.S(45,12,0,0)){a6=a7.b.B(a5.length)
if(!(a6>=0&&a6<a5.length))return A.a(a5,a6)
return A.q(["a","fire","k",a5[a6]],t.N,t.z)}q=A.a7(100,0,!1,t.i)
p=A.b([],a6)
for(r=0;r<s.length;++r)if(s[r]===20)p.push(r)
o=A.E(t.S)
for(r=0;r<s.length;++r){n=s[r]
if(n>10&&n<20)for(n=B.c.O(r,10),m=n-1,++n;m<=n;++m)for(l=B.c.u(r,10),k=l-1,++l,j=m>=0,i=m<10,h=m*10;k<=l;++k)if(j&&i&&k>=0&&k<10)o.j(0,h+k)}for(n=t.fT,l=t.dD,g=1;g<=5;++g){if(B.a.q(s,10+g))continue
f=B.ad[g-1]
for(e=0;e<2;++e){d=B.bW[e]
c=0
for(;;){if(!(c+(d?f:1)<=10))break
b=0
for(;;){if(!(b+(d?1:f)<=10))break
A:{j=A.b([],a6)
for(a=0;a<f;++a){i=d?a:0
h=d?0:a
j.push((c+i)*10+b+h)}if(B.a.G(j,new A.er(s,o)))break A
a0=new A.n(j,n.a(new A.es(s)),l).gl(0)
if(p.length!==0&&a0===0)break A
for(i=j.length,h=1+a0*30,a1=0;a1<j.length;j.length===i||(0,A.i)(j),++a1){k=j[a1]
if(!(k<s.length))return A.a(s,k)
if(s[k]===0){if(!(k<100))return A.a(q,k)
B.a.k(q,k,q[k]+h)}}}++b}++c}}}a2=B.a.gp(a5)
for(a6=a5.length,p=a7.b,a3=-1,e=0;e<a5.length;a5.length===a6||(0,A.i)(a5),++e){r=a5[e]
if(!(r<100))return A.a(q,r)
a4=q[r]+p.af()*(a7.gan()/10)
if(a4>a3){a3=a4
a2=r}}return A.q(["a","fire","k",a2],t.N,t.z)},
mh(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=b.R8,e=b.a
if(!(e>=0&&e<f.length))return A.a(f,e)
s=f[e]
e=b.to
r=e.h(0,"rl")
if(r==null)r=0
f=t.t
q=A.b([],f)
for(p=0;p<5;++p){o=e.h(0,"d"+p)
q.push(o==null?0:o)}if(r===0)return A.q(["a","roll","h",0],t.N,t.z)
if(r>=3)return A.q(["a","score","k",A.jJ(s,q)],t.N,t.z)
e=a.a.a
if(!(e<4))return A.a(B.aE,e)
n=B.aE[e]
m=A.kD(a,s,q)+B.bN[e]
for(e=a.b,l=31,k=0;k<31;++k){for(j=0,i=0;i<n;++i){o=A.b([],f)
for(p=0;p<5;++p){if((k&B.c.da(1,p))>>>0!==0){if(!(p<q.length))return A.a(q,p)
h=q[p]}else h=1+e.B(6)
o.push(h)}j+=A.kD(a,s,o)}g=j/n+e.af()*a.gan()/4
if(g>m){m=g
l=k}}if(l===31)return A.q(["a","score","k",A.jJ(s,q)],t.N,t.z)
return A.q(["a","roll","h",l],t.N,t.z)},
kD(a,b,c){var s,r,q=A.jJ(b,c),p=A.kr(c,q)
if(!(q>=0&&q<13))return A.a(B.aa,q)
s=B.aa[q]
r=q<6&&p>=(q+1)*3?12:0
return p*4-s*3+r},
nO(a,b){var s,r,q,p,o,n=a.b.a.c
A:{if(B.o===n){s=b.B(500)
r=a.a
q=!1
if(r>=0){p=a.p3
o=p.length
if(o!==0){if(!(r<o))return A.a(p,r)
r=p[r].length!==0}else r=q}else r=q
r=r?800:0
r=400+s+r
s=r
break A}if(B.z===n){s=a.RG===0?600+b.B(500):500+b.B(600)
break A}if(B.D===n){s=1400+b.B(1600)
break A}if(B.B===n||B.v===n||B.w===n){s=700+b.B(900)
break A}if(B.u===n){s=900+b.B(1200)
break A}if(B.n===n){s=600+b.B(700)
break A}if(B.x===n){s=a.to.h(0,"rl")
s=(s==null?0:s)===0?500+b.B(400):900+b.B(900)
break A}if(B.q===n){s=900+b.B(900)
break A}s=850+b.B(1000)+Math.min(a.gaD().length,8)*50
break A}return s},
my(a,b){var s,r
if(b.a<0)return null
if(b.gdB())return b.b.a.c===B.p?A.n_(a,b):A.mz(a,b)
if(!b.gaK())return null
s=b.b.a.c
A:{if(B.m===s||B.y===s){r=A.mC(a,b)
break A}if(B.C===s){r=A.mD(a,b)
break A}if(B.D===s){r=A.mB(a,b)
break A}if(B.o===s){r=A.q(["a","flip"],t.N,t.z)
break A}if(B.z===s){r=A.mA(a,b)
break A}if(B.A===s){r=A.mZ(a,b)
break A}if(B.p===s){r=A.n0(a,b)
break A}if(B.q===s){r=A.n3(a,b)
break A}if(B.B===s){r=A.n2(a,b)
break A}if(B.u===s){r=A.mc(a,b)
break A}if(B.v===s){r=A.mg(a,b)
break A}if(B.w===s){r=A.md(a,b)
break A}if(B.n===s){r=A.me(a,b)
break A}if(B.x===s){r=A.mh(a,b)
break A}if(B.f===s){r=A.D(t.N,t.z)
break A}r=null}if(s!==B.o)r.k(0,"tn",b.cy)
return r},
kL(a){return(a.b.af()-0.5)*a.gan()*1.6},
fd(a,b){var s=b.b
s=s==null?null:s.a
if(s==null){s=b.f
s=s==null?null:s.a}return s==null?-1:s},
mC(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a4.d,d=a4.b,c=d.p2.q(0,B.T),b=a4.a,a=a4.y,a0=a4.c,a1=a0.length,a2=b
do{a2=B.c.u(a2+a+a1,a1)
s=a0[a2]}while(!(s.d===0&&s.e===0)&&a2!==b)
r=s.c<=2
q=new A.fc(e)
for(a=a4.gaD(),a0=a.length,a1=a4.k3>0,s=a3.b,p=a3.a!==B.H,o=null,n=-1/0,m=0;m<a.length;a.length===a0||(0,A.i)(a),++m){l=a[m]
k=B.a.gD(l)
j=A.cY(k)
i=q.$1(l)
h=(s.af()-0.5)*a3.gan()*1.6+(l.length-1)*6
g=J.w(i)
if(g.gl(i)===0)h+=k.e!=null&&k.b==null&&c?-1e4:1e4
else if(c&&g.X(i,new A.fa())&&p)h-=600
if(j.e)h+=k.e!=null&&k.b==null&&c&&e.length<=4?14:-12
else{g=A.l(i)
h+=new A.n(i,g.i("j(1)").a(new A.fb(a3,k)),g.i("n<1>")).gl(0)*1.5}g=j.a
if(g>0){f=r?16:4
h+=f+g*0.4}if(j.b||j.c)h+=r?12:3
if(j.d)h+=5
if(a1)h+=30
if(k.f==null&&k.e==null)h+=k.c*0.3
if(h>n){n=h
o=l}}if(o==null||n<-400)return A.q(["a",a4.at?"pass":"draw"],t.N,t.z)
i=q.$1(o)
a=A.D(t.N,t.z)
a.k(0,"a","play")
a.k(0,"c",A.V(o))
if(A.cY(B.a.gp(o)).e)a.k(0,"s",new A.f9(a3).$1(i))
if(d.dx&&J.M(i)===1&&a3.S(55,85,96,100))a.k(0,"call",!0)
return a},
mz(a,b){var s=J.z(B.a.bs(b.CW,new A.f_(b)),2),r=A.m(b.d,t.U)
B.a.R(r,new A.f0(new A.f1(new A.f2(b))))
return A.q(["a","give","c",A.V(A.aE(r,0,A.b7(s,"count",t.S),A.l(r).c))],t.N,t.z)},
mD(a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=a9.gbw(),a6=a9.b.p2.q(0,B.V),a7=new A.fg(a9)
for(s=a9.gT(),r=s.$ti,s=new A.az(s.a(),r.i("az<1>")),q=a9.a,r=r.c,p=a9.c,o=!1;s.m();){n=s.b
if(n==null)n=r.a(n)
if(n!==q){if(n>>>0!==n||n>=p.length)return A.a(p,n)
n=p[n].c<=2}else n=!1
if(n)o=!0}for(s=a9.gaD(),r=s.length,q=a5.b,p=J.w(q),n=a9.d,m=a8.b,l=a8.a!==B.H,k=A.l(n),j=k.i("j(1)"),k=k.i("n<1>"),i=!o,h=null,g=-1/0,f=0;f<s.length;s.length===r||(0,A.i)(s),++f){e=s[f]
d=B.a.gp(e).c
c=a5.am(d)
b=n.length-e.length
a=(m.af()-0.5)*a8.gan()*1.6
if(b===0)a+=d===2&&a6?-1e4:1e4
if(b>0&&a6&&l&&new A.n(n,j.a(new A.fe(e)),k).X(0,new A.ff()))a-=60
a0=p.gC(q)?2.2:1.5
a1=e.length
a2=a7.$1(d)
a3=e.length
if(typeof a2!=="number")return a2.b1()
a=a-c*a0+a1*7-(a2-a3)*6
if(c>=14)a-=n.length>5&&i?14:2
if(a3===4)a+=6
if(a>g){g=a
h=e}}if(h==null)return A.q(["a","pass"],t.N,t.z)
a4=!i||n.length<=4?-60:-30
if(a9.gdq()&&g<a4)return A.q(["a","pass"],t.N,t.z)
return A.q(["a","play","c",A.V(h)],t.N,t.z)},
mB(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=t.S,c=A.D(d,t.v)
for(s=b.d,r=s.length,q=t.Y,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=s[p]
n=o.c
m=c.h(0,n)
if(m==null){m=A.b([],q)
c.k(0,n,m)
n=m}else n=m
B.a.j(n,o)}r=b.ok
if(r===0){d=c.$ti.i("al<1>")
l=A.m(new A.al(c,d),d.i("e.E"))
B.a.R(l,new A.f5(c))
d=a.S(45,25,10,5)?a.b.B(l.length):0
if(!(d>=0&&d<l.length))return A.a(l,d)
k=l[d]
d=c.h(0,k)
d.toString
j=A.m(d,t.U)
d=j.length
if(d<3&&s.length>d+1&&a.S(25,30,30,25))B.a.j(j,B.a.bs(s,new A.f6(j)))
return A.q(["a","play","c",A.V(j),"r",k],t.N,t.z)}i=c.h(0,r)
if(i==null)i=B.b
r=b.p2
h=B.a.gD(r)
g=B.a.U(r,0,new A.f7(),d)
q=Math.max(0,g-4)
n=i.length
f=4+h*9+q*14+n*16-Math.min(30,g*2)
if(n===0)f+=12
q=b.c
m=b.z
if(!(m>=0&&m<q.length))return A.a(q,m)
if(q[m].c===0)f+=45
if(a.a===B.H)f=f*0.6+10
if(h+n>4)f=100
if(a.b.B(100)<f)return A.q(["a","doubt","v",r.length],t.N,t.z)
if(i.length!==0)return A.q(["a","play","c",A.V(i)],t.N,t.z)
e=A.m(s,t.U)
B.a.R(e,new A.f8(c))
return A.q(["a","play","c",A.V(A.aE(e,0,A.b7(s.length>6&&a.S(15,25,30,25)?2:1,"count",d),A.l(e).c))],t.N,t.z)},
mA(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=b0.RG
if(a8===0)return A.q(["a","roll"],t.N,t.z)
s=b0.b.p2.q(0,B.E)
r=b0.c.length
q=new A.f4(r,b0)
for(p=b0.R8,o=b0.a,n=A.kj(p,o,a8,s),m=n.length,l=r===2,k=a9.b,j=o*2,i=-1,h=-1/0,g=0;g<n.length;n.length===m||(0,A.i)(n),++g){f=n[g]
if(!(o>=0&&o<p.length))return A.a(p,o)
e=p[o]
if(!(f<e.length))return A.a(e,f)
d=e[f]
c=A.eb(p,o,f,a8,s)
if(c<1||c>56)b=-1
else{if(l)e=j
else e=o
b=B.c.u(e*14+c-1,56)}a=(k.af()-0.5)*a9.gan()*1.6+c*0.12
if(d===0)a+=16
if(c===62)a+=22
if(d<=56&&c>56)a+=14
e=p.length
a0=b>=0
a1=0
for(;;){if(!(a1<r&&a0))break
A:{if(a1===o)break A
if(!(a1<e))return A.a(p,a1)
a2=p[a1]
a3=a2.length
a4=a1*2
a5=0
for(;a5<a3;++a5){a6=a2[a5]
if(a6<1||a6>56)a7=-1
else a7=B.c.u((l?a4:a1)*14+a6-1,56)
if(a7===b)a+=18+a6*0.5}}++a1}if(d<1||d>56)e=-1
else e=B.c.u((l?j:o)*14+d-1,56)
e=q.$1(e)
if(typeof e!=="number")return e.bh()
a0=q.$1(b)
if(typeof a0!=="number")return a0.bh()
a+=e*5-a0*6
if(a>h){h=a
i=f}}return A.q(["a","move","h",i],t.N,t.z)},
cq(a,b,c){return B.a.ag(b,new A.hz(c))},
hx(a,b,c){return B.a.ag(b,new A.hy(c))},
mZ(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=b.to.h(0,"bid")
if(g==null)g=0
if(g>0)return A.mY(a,b,g)
s=b.gdG()
r=b.gaD()
q=A.l(r)
p=q.i("B<1,o>")
o=A.m(new A.B(r,q.i("o(1)").a(new A.h8()),p),p.i("P.E"))
n=b.gbx()
if(o.length===1||a.S(35,10,2,0)){r=a.b.B(o.length)
if(!(r>=0&&r<o.length))return A.a(o,r)
return A.q(["a","play","c",A.b([o[r].gJ()],t.s)],t.N,t.z)}m=new A.he(s)
r=n.length
if(r===0){r=A.l(o)
q=r.i("j(1)")
r=r.i("n<1>")
p=r.i("e.E")
l=A.m(new A.n(o,q.a(new A.h9(s)),r),p)
if(l.length!==0)return A.q(["a","play","c",A.b([B.a.gp(l).gJ()],t.s)],t.N,t.z)
k=A.m(new A.n(o,q.a(new A.ha(s)),r),p)
return A.q(["a","play","c",A.b([A.cq(a,k.length===0?o:k,m).gJ()],t.s)],t.N,t.z)}if(r>=2&&A.jG(n,s,A.kq())===n.length-2){r=A.l(o)
q=r.i("n<1>")
k=A.m(new A.n(o,r.i("j(1)").a(new A.hb(s)),q),q.i("e.E"))
r=k.length===0?o:k
return A.q(["a","play","c",A.b([A.hx(a,r,new A.hc(s)).gJ()],t.s)],t.N,t.z)}r=A.b([],t.Y)
for(q=o.length,p=t.U,j=0;j<o.length;o.length===q||(0,A.i)(o),++j){i=o[j]
h=A.m(n,p)
h.push(i)
if(A.jG(h,s,A.kq())===n.length)r.push(i)}if(r.length!==0)return A.q(["a","play","c",A.b([A.cq(a,r,new A.hd(s)).gJ()],t.s)],t.N,t.z)
return A.q(["a","play","c",A.b([A.cq(a,o,m).gJ()],t.s)],t.N,t.z)},
mY(a,b,c){var s,r,q,p,o,n,m,l,k=b.r,j=k.length===0?null:B.a.gp(B.a.gp(k)),i=new A.h7(b,j,a)
k=a.a.a
if(!(k<4))return A.a(B.aA,k)
s=B.aA[k]
if(j==null)return A.q(["a","bid"],t.N,t.z)
if(c===1){k=j.f.a
r=i.$1(k)
if(typeof r!=="number")return r.fs()
q=t.N
p=t.z
return r>=s?A.q(["a","bid","s",k],q,p):A.q(["a","bid"],q,p)}for(k=j.f,o=-1,n=0,m=0;m<4;++m){if(m===k.a)continue
l=i.$1(m)
if(l>n){n=l
o=m}}k=t.N
r=t.z
return n>=s?A.q(["a","bid","s",o],k,r):A.q(["a","bid"],k,r)},
k1(a,b){var s,r=b.f
if(r===B.N&&b.c>=12)r=40+b.c
else{s=b.c
r=r===B.M?20+s:s}return r},
kX(a){return new A.hE(a)},
n_(a,b){var s=A.m(b.d,t.U)
B.a.R(s,new A.hf(a))
if(a.S(40,10,0,0))B.a.al(s,a.b)
return A.q(["a","give","c",A.V(A.aE(s,0,A.b7(3,"count",t.S),A.l(s).c))],t.N,t.z)},
n0(a,b){var s,r,q,p,o,n,m,l,k=b.gaD(),j=A.l(k),i=j.i("B<1,o>"),h=A.m(new A.B(k,j.i("o(1)").a(new A.hg()),i),i.i("P.E")),g=b.gbx()
if(h.length===1||a.S(35,10,2,0)){k=a.b.B(h.length)
if(!(k>=0&&k<h.length))return A.a(h,k)
return A.q(["a","play","c",A.b([h[k].gJ()],t.s)],t.N,t.z)}if(g.length===0){k=A.l(h)
j=k.i("n<1>")
s=A.m(new A.n(h,k.i("j(1)").a(new A.hh()),j),j.i("e.E"))
k=s.length===0?h:s
return A.q(["a","play","c",A.b([A.cq(a,k,A.kX(a)).gJ()],t.s)],t.N,t.z)}r=B.a.gp(g).f
if(B.a.gp(h).f!=r)return A.q(["a","play","c",A.b([A.hx(a,h,A.kX(a)).gJ()],t.s)],t.N,t.z)
k=A.l(g)
j=A.l(h)
i=j.i("j(1)")
j=j.i("n<1>")
q=j.i("e.E")
p=A.m(new A.n(h,i.a(new A.hi(new A.bm(new A.n(g,k.i("j(1)").a(new A.hj(r)),k.i("n<1>")),k.i("c(1)").a(new A.hk()),k.i("bm<1,c>")).ag(0,B.a2))),j),q)
if(p.length!==0)return A.q(["a","play","c",A.b([A.hx(a,p,new A.hl()).gJ()],t.s)],t.N,t.z)
k=g.length
o=b.c.length
n=B.a.X(g,new A.hm())
m=A.m(new A.n(h,i.a(new A.hn()),j),q)
l=m.length===0?h:m
return A.q(["a","play","c",A.b([(k===o-1&&n?A.hx(a,l,new A.ho()):A.cq(a,l,new A.hp())).gJ()],t.s)],t.N,t.z)},
n3(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=b.to,f=g.h(0,"o"+b.a)===1,e=b.d
if(!b.at){g=b.f
s=g.length===0?null:B.a.gD(g)
if(s!=null)g=!(s.f!=null&&s.c===0)&&a.S(10,50,85,95)
else g=!1
if(g){g=A.m(e,t.U)
g.push(s)
g=A.kV(a,g)
r=A.l(g)
if(!new A.n(g,r.i("j(1)").a(new A.hA(s)),r.i("n<1>")).gC(0))return A.q(["a","take"],t.N,t.z)}return A.q(["a","draw"],t.N,t.z)}q=A.kV(a,e)
p=B.a.U(q,0,new A.hB(),t.S)
if(q.length!==0)r=(f||p>=51)&&a.S(60,90,100,100)
else r=!1
if(r){g=A.b([],t.E)
for(r=q.length,o=0;o<q.length;q.length===r||(0,A.i)(q),++o)g.push(A.V(q[o]))
return A.q(["a","meld","m",g],t.N,t.z)}if(f&&e.length>1)for(r=b.r,n=t.U,m=0;m<r.length;++m)for(l=e.length,o=0;o<e.length;e.length===l||(0,A.i)(e),++o){k=e[o]
if(!(m<r.length))return A.a(r,m)
j=A.m(r[m],n)
j.push(k)
if(A.bZ(j)!=null)return A.q(["a","add","k",m,"c",A.b([k.gJ()],t.s)],t.N,t.z)}r=A.l(e)
n=r.i("n<1>")
i=A.m(new A.n(e,r.i("j(1)").a(new A.hC(g.h(0,"tk"))),n),n.i("e.E"))
h=i.length===0?e:i
return A.q(["a","play","c",A.b([A.cq(a,h,new A.hD(e,a)).gJ()],t.s)],t.N,t.z)},
kV(a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=A.l(a7),a5=a4.i("j(1)")
a4=a4.i("n<1>")
s=a4.i("e.E")
r=A.m(new A.n(a7,a5.a(A.oZ()),a4),s)
q=A.m(new A.n(a7,a5.a(new A.hq()),a4),s)
a4=t.u
p=A.b([],a4)
for(a5=t.e_,s=t.U,o=2;o<=14;++o){n=A.D(a5,s)
for(m=q.length,l=0;l<q.length;q.length===m||(0,A.i)(q),++l){k=q[l]
if(k.c===o){j=k.f
j.toString
n.dD(j,new A.hr(k))}}m=n.$ti.i("am<2>")
i=A.m(new A.am(n,m),m.i("e.E"))
if(i.length>=3)B.a.j(p,i)
if(i.length===2&&r.length!==0){m=A.m(i,s)
m.push(B.a.gp(r))
B.a.j(p,m)}}for(a5=t.Y,m=t.S,l=0;l<4;++l){h=B.I[l]
g=A.D(m,s)
for(j=q.length,f=0;f<q.length;q.length===j||(0,A.i)(q),++f){k=q[f]
if(k.f===h)g.dD(k.c,new A.hs(k))}j=g.$ti.i("al<1>")
e=A.m(new A.al(g,j),j.i("e.E"))
B.a.cg(e)
for(d=0;d<e.length;d=b){j=g.h(0,e[d])
j.toString
c=A.b([j],a5)
b=d+1
a=b
for(;;){j=e.length
if(!(a<j&&e[a]===e[a-1]+1))break
j=A.m(c,s)
if(!(a<e.length))return A.a(e,a)
a0=g.h(0,e[a])
a0.toString
j.push(a0)
if(j.length>=3)B.a.j(p,j);++a
c=j}a0=!1
if(r.length!==0)if(b<j){a0=e[b]
if(!(d<j))return A.a(e,d)
a0=a0-e[d]<=2}if(a0){if(!(d<j))return A.a(e,d)
j=g.h(0,e[d])
j.toString
if(!(b<e.length))return A.a(e,b)
a0=g.h(0,e[b])
a0.toString
B.a.j(p,A.b([j,a0,B.a.gp(r)],a5))}}}B.a.ak(p,new A.ht())
B.a.R(p,new A.hu())
a1=A.E(m)
a2=A.b([],a4)
for(a4=p.length,l=0;l<p.length;p.length===a4||(0,A.i)(p),++l){a3=p[l]
if(B.a.G(a3,new A.hv(a1)))continue
B.a.j(a2,a3)
a1.E(0,B.a.dA(a3,new A.hw(),m))}return a2},
n2(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=A.b([],t.p)
for(s=b.R8,r=s.length,q=t.S,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=A.m(s[p],q)
g.push(o)}n=b.a+1
s=A.b([],t.t)
for(p=0;p<7;++p){m=B.ag[p]
if(A.c1(g,m)>=0)s.push(m)}if(a.S(30,8,0,0)){g=a.b.B(s.length)
if(!(g>=0&&g<s.length))return A.a(s,g)
return A.q(["a","drop","k",s[g]],t.N,t.z)}r=a.a.a
if(!(r<4))return A.a(B.aC,r)
l=B.aC[r]
k=B.a.gp(s)
for(r=s.length,q=3-n,o=l-1,j=3221225472,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){m=s[p]
i=A.c1(g,m)
if(!(i>=0&&i<g.length))return A.a(g,i)
B.a.k(g[i],m,n)
h=A.kp(g,i,m).length!==0?1048576:-A.kW(a,g,q,o,-1073741824,1073741824)
if(!(i<g.length))return A.a(g,i)
B.a.k(g[i],m,0)
if(h>j){j=h
k=m}}return A.q(["a","drop","k",k],t.N,t.z)},
kW(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i=A.b([],t.t)
for(s=0;s<7;++s){r=B.ag[s]
if(A.c1(b,r)>=0)i.push(r)}q=i.length
if(q===0)return 0
if(d<=0)return A.n1(a,b,c)
for(p=3-c,o=d-1,n=-f,m=1048576+d,l=3221225472,s=0;s<i.length;i.length===q||(0,A.i)(i),++s){r=i[s]
k=A.c1(b,r)
if(!(k>=0&&k<b.length))return A.a(b,k)
B.a.k(b[k],r,c)
j=A.kp(b,k,r).length!==0?m:-A.kW(a,b,p,o,n,-e)
if(!(k<b.length))return A.a(b,k)
B.a.k(b[k],r,0)
if(j>l)l=j
if(l>e)e=l
if(e>=f)break}return l},
n1(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
for(s=a1.length,r=3-a2,q=0,p=0;p<6;++p){if(!(p<s))return A.a(a1,p)
o=a1[p]
if(3>=o.length)return A.a(o,3)
o=o[3]
if(o===a2)q+=3
if(o===r)q-=3}for(n=0;n<4;++n){o=B.W[n]
m=o.a
l=o.b
for(o=m*3,k=l*3,p=0;p<6;++p)for(j=p+o,i=j<6,h=0;h<7;++h){g=h+k
if(j<0||!i||g<0||g>=7)continue
for(f=0,e=0,d=0;d<4;++d){c=p+m*d
if(!(c>=0&&c<s))return A.a(a1,c)
c=a1[c]
b=h+l*d
if(!(b>=0&&b<c.length))return A.a(c,b)
a=c[b]
if(a===a2)++f
if(a===r)++e}if(e===0){if(!(f<5))return A.a(B.aF,f)
q+=B.aF[f]}if(f===0){if(!(e<5))return A.a(B.aM,e)
q-=B.aM[e]}}}return q},
e4:function e4(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j},
iN:function iN(a){this.a=a},
iO:function iO(a){this.a=a},
ao:function ao(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
d7:function d7(a,b){this.a=a
this.b=b},
eI:function eI(a){this.a=a},
eG:function eG(){},
eH:function eH(a){this.a=a},
ev:function ev(a){this.a=a},
eu:function eu(a){this.a=a},
ez:function ez(){},
eA:function eA(){},
eB:function eB(){},
ex:function ex(){},
eC:function eC(a){this.a=a},
eD:function eD(a){this.a=a},
eE:function eE(a){this.a=a},
eF:function eF(){},
ew:function ew(a,b,c){this.a=a
this.b=b
this.c=c},
et:function et(){},
ey:function ey(){},
eq:function eq(){},
er:function er(a,b){this.a=a
this.b=b},
es:function es(a){this.a=a},
fc:function fc(a){this.a=a},
f9:function f9(a){this.a=a},
fa:function fa(){},
fb:function fb(a,b){this.a=a
this.b=b},
f_:function f_(a){this.a=a},
f2:function f2(a){this.a=a},
f3:function f3(a){this.a=a},
f1:function f1(a){this.a=a},
f0:function f0(a){this.a=a},
fg:function fg(a){this.a=a},
fh:function fh(a){this.a=a},
fe:function fe(a){this.a=a},
ff:function ff(){},
f5:function f5(a){this.a=a},
f6:function f6(a){this.a=a},
f7:function f7(){},
f8:function f8(a){this.a=a},
f4:function f4(a,b){this.a=a
this.b=b},
hz:function hz(a){this.a=a},
hy:function hy(a){this.a=a},
h8:function h8(){},
he:function he(a){this.a=a},
h9:function h9(a){this.a=a},
ha:function ha(a){this.a=a},
hb:function hb(a){this.a=a},
hc:function hc(a){this.a=a},
hd:function hd(a){this.a=a},
h7:function h7(a,b,c){this.a=a
this.b=b
this.c=c},
hE:function hE(a){this.a=a},
hf:function hf(a){this.a=a},
hg:function hg(){},
hh:function hh(){},
hj:function hj(a){this.a=a},
hk:function hk(){},
hi:function hi(a){this.a=a},
hl:function hl(){},
hm:function hm(){},
hn:function hn(){},
ho:function ho(){},
hp:function hp(){},
hA:function hA(a){this.a=a},
hB:function hB(){},
hC:function hC(a){this.a=a},
hD:function hD(a,b){this.a=a
this.b=b},
hq:function hq(){},
hr:function hr(a){this.a=a},
hs:function hs(a){this.a=a},
ht:function ht(){},
hu:function hu(){},
hv:function hv(a){this.a=a},
hw:function hw(){},
fj(a){var s=$.kM.h(0,a)
if(s==null){s=A.mE(a)
$.kM.k(0,a,s)}return s},
mE(a){var s,r,q,p,o,n,m,l,k,j="Carte invalide",i=null,h=B.e.V(a,".")
if(h<1)throw A.h(A.cb(j,a))
s=A.cZ(B.e.b2(a,h+1),i,i)
r=B.e.ab(a,0,h)
for(q=0;q<8;++q){p=B.Q[q]
if(p.c===r)return new A.o(s,i,0,p,i,i)}for(o=r.length,q=0;q<4;++q){p=B.I[q]
if(0>=o)return A.a(r,0)
if(p.c===r[0])return new A.o(s,i,A.cZ(B.e.b2(r,1),i,i),i,i,p)}n=A.dk(new A.n(B.ae,t.a2.a(new A.fi(r)),t.gU),t._)
m=n==null
if(m){if(0>=o)return A.a(r,0)
l=r[0]!=="n"}else l=!1
if(l)throw A.h(A.cb("Couleur invalide",a))
for(l=o>1,q=0;q<4;++q){k=B.bX[q]
if(l&&k.c===r[1])return new A.o(s,n,o>2?A.cZ(B.e.b2(r,2),i,i):0,i,k,i)}if(m)throw A.h(A.cb(j,a))
return new A.o(s,n,A.cZ(B.e.b2(r,1),i,i),i,i,i)},
be(a){var s,r=A.b([],t.Y)
t.g.a(a)
s=J.C(a==null?B.r:a)
while(s.m())r.push(A.fj(A.v(s.gn())))
return r},
V(a){var s,r=A.b([],t.s)
for(s=J.C(a);s.m();)r.push(s.gn().gJ())
return r},
j9(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=null,b=A.b([],t.Y)
A:{s=a.a.c
if(B.f===s)break A
if(B.m===s){for(r=0,q=0;q<4;++q){p=B.ae[q]
for(o=0;o<=9;++o){n=r+1
B.a.j(b,new A.o(r,p,o,c,c,c))
if(o>0){r=n+1
B.a.j(b,new A.o(n,p,o,c,c,c))}else r=n}for(m=0;m<2;++m,r=n){n=r+1
B.a.j(b,new A.o(r,p,0,c,B.am,c))
r=n+1
B.a.j(b,new A.o(n,p,0,c,B.al,c))
n=r+1
B.a.j(b,new A.o(r,p,2,c,B.a1,c))}}for(m=0;m<4;++m,r=n){n=r+1
B.a.j(b,new A.o(r,c,0,c,B.ak,c))}for(q=0;q<9;++q,r=n){n=r+1
B.a.j(b,new A.o(r,c,B.c_[q],c,B.a1,c))}return b}if(B.z===s||B.B===s||B.u===s||B.v===s||B.w===s||B.n===s||B.x===s)return b
if(B.A===s){for(r=0,q=0;q<4;++q){l=B.I[q]
for(o=7;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.o(r,c,o,c,c,l))}}return b}if(B.p===s){for(k=a.b===3,r=0,q=0;q<4;++q){l=B.I[q]
for(j=l===B.aO,o=2;o<=14;++o){if(k&&j&&o===2)continue
n=r+1
B.a.j(b,new A.o(r,c,o,c,c,l))
r=n}}return b}if(B.q===s){for(r=0,i=0;i<2;++i)for(q=0;q<4;++q){l=B.I[q]
for(o=2;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.o(r,c,o,c,c,l))}}for(q=0;q<4;++q,r=n){n=r+1
B.a.j(b,new A.o(r,c,0,c,c,B.I[q]))}return b}if(B.C===s||B.y===s||B.D===s||B.o===s){k=s===B.y
j=a.b>4
r=0
i=0
for(;;){if(!(i<(k&&j?2:1)))break
for(q=0;q<4;++q){l=B.I[q]
for(o=2;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.o(r,c,o,c,c,l))}}++i}return b}}for(k=a.r,j=a.w,h=a.x,r=0,g=0;g<k;++g)for(f=j.length,q=0;q<j.length;j.length===f||(0,A.i)(j),++q){p=j[q]
for(e=h.length,d=0;d<h.length;h.length===e||(0,A.i)(h),++d,r=n){n=r+1
B.a.j(b,new A.o(r,p,h[d],c,c,c))}}for(k=a.y,q=0;q<8;++q){l=B.Q[q]
m=0
for(;;){j=k.h(0,l)
if(!(m<(j==null?0:j)))break
n=r+1
B.a.j(b,new A.o(r,c,0,l,c,c));++m
r=n}}return b},
af:function af(a,b,c){this.c=a
this.a=b
this.b=c},
a3:function a3(a,b,c){this.c=a
this.a=b
this.b=c},
b4:function b4(a,b,c){this.c=a
this.a=b
this.b=c},
an:function an(a,b,c){this.c=a
this.a=b
this.b=c},
o:function o(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
fi:function fi(a){this.a=a},
l4(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){return new A.ia(a1,a7,i,b4,a5,a6,d,b1,b5,a3,p,r,q,s,a4,a2,f,e,a9,b,b0,n,m,o,j,k,b2,b3,h,g,a0,a,c,a8,l)},
dL(c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2=t.s,c3=t.bB,c4=t.bx,c5=A.m(new A.B(A.b(A.v(c6.h(0,"flags")).split(""),c2),c3.a(new A.ib()),c4),c4.i("P.E"))
c4=A.b(A.v(c6.h(0,"powers")).split(","),c2)
t.e4.a(A.kg())
s=t.bt
r=s.i("P.E")
q=A.m(new A.B(c4,A.kg(),s),r)
p=A.e6(c6.h(0,"events"))
if(p==null)p=""
c4=A.b_(B.bZ,A.v(c6.h(0,"mode")),t.dI)
o=A.d(c6.h(0,"seats"))
n=A.d(c6.h(0,"hand"))
m=A.d(c6.h(0,"turn"))
l=A.d(c6.h(0,"react"))
k=A.d(c6.h(0,"rounds"))
j=A.d(c6.h(0,"copies"))
i=A.b([],t.C)
for(h=A.v(c6.h(0,"suits")).split(""),g=h.length,f=0;f<g;++f)i.push(B.a.bs(B.ae,new A.ic(h[f])))
s=A.m(new A.B(A.b(A.v(c6.h(0,"values")).split(","),c2),A.kg(),s),r)
r=A.D(t.a,t.S)
for(f=0;f<8;++f){e=B.Q[f]
h=e.a
if(!(h<q.length))return A.a(q,h)
r.k(0,e,q[h])}h=c5.length
if(0>=h)return A.a(c5,0)
g=c5[0]
if(1>=h)return A.a(c5,1)
d=c5[1]
if(2>=h)return A.a(c5,2)
c=c5[2]
if(3>=h)return A.a(c5,3)
b=c5[3]
if(4>=h)return A.a(c5,4)
a=c5[4]
if(5>=h)return A.a(c5,5)
a0=c5[5]
if(6>=h)return A.a(c5,6)
a1=c5[6]
if(7>=h)return A.a(c5,7)
a2=c5[7]
if(8>=h)return A.a(c5,8)
a3=c5[8]
if(9>=h)return A.a(c5,9)
a4=c5[9]
if(10>=h)return A.a(c5,10)
a5=c5[10]
if(11>=h)return A.a(c5,11)
a6=c5[11]
if(12>=h)return A.a(c5,12)
a7=c5[12]
if(13>=h)return A.a(c5,13)
h=c5[13]
a8=A.d(c6.h(0,"combo"))
a9=A.b_(B.bS,A.v(c6.h(0,"draw")),t.cZ)
b0=A.d(c6.h(0,"atk"))
b1=A.d(c6.h(0,"steal"))
b2=A.d(c6.h(0,"pen"))
b3=A.d(c6.h(0,"win"))
b4=t.h
b5=A.E(b4)
for(b6=A.b(p.split(","),c2),b7=c3.a(new A.id()),b6=B.a.gv(b6),b8=t.fj,b7=new A.a4(b6,b7,b8);b7.m();)b5.j(0,A.b_(B.bQ,b6.gn(),b4))
b4=A.d(c6.h(0,"evp"))
b6=A.d(c6.h(0,"max"))
b7=A.b_(B.bY,A.v(c6.h(0,"bot")),t.bj)
b9=t.W
c0=A.E(b9)
c1=A.e6(c6.h(0,"house"))
c2=A.b((c1==null?"":c1).split(","),c2)
c3=c3.a(new A.ie())
c2=B.a.gv(c2)
b8=new A.a4(c2,c3,b8)
while(b8.m())c0.j(0,A.b_(B.bR,c2.gn(),b9))
return A.l4(a7,b0,b7,j,a0,a9,b4,b5,n,a3,a4,c0,b2,a2,b3,g,c,d,a8,b6,c4,a,r,b,l,k,o,h,a1,b1,i,a5,a6,m,s)},
I:function I(a,b,c){this.c=a
this.a=b
this.b=c},
U:function U(a,b){this.a=a
this.b=b},
Y:function Y(a,b){this.a=a
this.b=b},
aZ:function aZ(a,b){this.a=a
this.b=b},
aI:function aI(a,b){this.a=a
this.b=b},
a6:function a6(a,b){this.a=a
this.b=b},
ia:function ia(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p
_.ch=q
_.CW=r
_.cx=s
_.cy=a0
_.db=a1
_.dx=a2
_.dy=a3
_.fr=a4
_.fx=a5
_.fy=a6
_.go=a7
_.id=a8
_.k1=a9
_.k2=b0
_.k3=b1
_.k4=b2
_.ok=b3
_.p1=b4
_.p2=b5},
ig:function ig(){},
im:function im(){},
io:function io(){},
ih:function ih(){},
ii:function ii(a){this.a=a},
ij:function ij(){},
ik:function ik(){},
il:function il(){},
ib:function ib(){},
ic:function ic(a){this.a=a},
id:function id(){},
ie:function ie(){},
jT(a,b){var s,r=a.a.a.c
A:{if(B.f===r){s=new A.O(a,b,A.b([],t.m))
break A}if(B.m===r||B.y===r){s=new A.ds(a,b,A.b([],t.m))
break A}if(B.C===r){s=new A.dG(a,b,A.b([],t.m))
break A}if(B.D===r){s=new A.dt(a,b,A.b([],t.m))
break A}if(B.o===r){s=new A.d6(a,b,A.b([],t.m))
break A}if(B.z===r){s=new A.d8(a,b,A.b([],t.m))
break A}if(B.A===r){s=new A.c5(a,b,A.b([],t.m))
break A}if(B.p===r){s=new A.c8(a,b,A.b([],t.m))
break A}if(B.q===r){s=new A.ct(a,b,A.b([],t.m))
break A}if(B.B===r){s=new A.dI(a,b,A.b([],t.m))
break A}if(B.u===r){s=new A.de(a,b,A.b([],t.m))
break A}if(B.v===r){s=new A.dK(a,b,A.b([],t.m))
break A}if(B.w===r){s=new A.du(a,b,A.b([],t.m))
break A}if(B.n===r){s=new A.dD(a,b,A.b([],t.m))
break A}if(B.x===r){s=new A.dT(a,b,A.b([],t.m))
break A}s=null}return s},
mF(a,b,c,d){var s,r,q,p,o,n,m,l,k=a.dr(b.length).cc()
if(k.length!==0)throw A.h(A.c3("Configuration invalide : "+A.x(k)))
if(A.aB(b,A.l(b).c).a!==b.length)throw A.h(A.c3("Joueurs en double"))
s=A.b([],t.c)
for(r=t.Y,q=t.N,p=t.S,o=a.id,n=0;n<b.length;++n){m=b[n]
l=o?B.c.u(n,2):n
s.push(new A.aQ(m,l,A.b([],r),A.D(q,p)))}s=A.jT(A.jU(a,s),c)
s.ci(d)
return s},
mG(a,b,c,d,e,f,g){var s,r,q,p,o=t.S,n=A.D(o,o)
for(s=0;s<b;++s){r=g.$1(s)
q=n.h(0,g.$1(s))
if(q==null)q=0
p=f.$1(s)
if(typeof p!=="number")return A.by(p)
n.k(0,r,q+p)}o=J.jX(b,o)
for(s=0;s<b;++s)o[s]=s
B.a.R(o,new A.fA(a,new A.fz(c),n,g,f,d,e))
return o},
mH(a){return A.mG(a.b,a.c.length,new A.fB(a),new A.fC(a),new A.fD(a),new A.fE(a),new A.fF(a))},
oF(a,b,c){var s
if(c<1||c>56)s=-1
else s=B.c.u((b===2?a*2:a)*14+c-1,56)
return s},
eb(a,b,c,d,e){var s,r,q,p,o
if(!(b>=0&&b<a.length))return A.a(a,b)
s=J.z(a[b],c)
if(s===62)return-1
if(s===0)r=d===6?1:-1
else r=s+d
if(r>62)r=e?-1:62
if(r<0)return-1
q=r!==62
p=0
for(;;){if(!(b<a.length))return A.a(a,b)
if(!(p<J.M(a[b])))break
o=!1
if(p!==c)if(q){if(!(b<a.length))return A.a(a,b)
o=J.z(a[b],p)===r}if(o)return-1;++p}return r},
kj(a,b,c,d){var s=A.b([],t.t),r=0
for(;;){if(!(b>=0&&b<a.length))return A.a(a,b)
if(!(r<J.M(a[b])))break
if(A.eb(a,b,r,c,d)>0)s.push(r);++r}return s},
mt(a,b){var s,r,q=J.w(a),p=b.a,o=J.w(p)
if(q.gl(a)!==o.gl(p))return!1
for(s=b.$ti.y[1],r=0;r<q.gl(a);++r)if(q.h(a,r)!==s.a(o.h(p,r)))return!1
return!0},
kn(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=t.t,d=A.b([],e),c=A.b([],e)
for(s=0;s<15;s=q)for(r=s-1,q=s+1,e=s*15,p=0;p<15;++p){if(!(s<a.length))return A.a(a,s)
if(J.z(a[s],p)!==0)continue
o=e+p
B.a.j(c,o)
n=p-1
m=p+1
l=r
k=!1
for(;;){if(!(l<=q&&!k))break
j=l>=0
i=l<15
h=n
for(;;){if(!(h<=m&&!k))break
k=!1
if(j)if(i){if(h>=0)if(h<15){if(!(l<a.length))return A.a(a,l)
g=J.z(a[l],h)!==0}else g=k
else g=k
k=g}++h}++l}if(k)B.a.j(d,o)}if(c.length===225)return 112
f=d.length===0?c:d
e=b.B(f.length)
if(!(e>=0&&e<f.length))return A.a(f,e)
return f[e]},
O:function O(a,b,c){this.a=a
this.b=b
this.c=c},
fk:function fk(a){this.a=a},
fs:function fs(a){this.a=a},
fl:function fl(){},
fv:function fv(){},
ft:function ft(){},
fu:function fu(){},
fq:function fq(a){this.a=a},
fr:function fr(a){this.a=a},
fw:function fw(){},
fx:function fx(){},
fy:function fy(a){this.a=a},
fo:function fo(a){this.a=a},
fp:function fp(){},
fn:function fn(a,b,c){this.a=a
this.b=b
this.c=c},
fm:function fm(){},
fz:function fz(a){this.a=a},
fA:function fA(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
fE:function fE(a){this.a=a},
fC:function fC(a){this.a=a},
fD:function fD(a){this.a=a},
fB:function fB(a){this.a=a},
fF:function fF(a){this.a=a},
d6:function d6(a,b,c){this.a=a
this.b=b
this.c=c},
eh:function eh(a){this.a=a},
ei:function ei(a,b){this.a=a
this.b=b},
ej:function ej(a){this.a=a},
d8:function d8(a,b,c){this.a=a
this.b=b
this.c=c},
eK:function eK(){},
eL:function eL(){},
df:function df(){},
de:function de(a,b,c){this.a=a
this.b=b
this.c=c},
eW:function eW(){},
eX:function eX(a){this.a=a},
eY:function eY(){},
dK:function dK(a,b,c){this.a=a
this.b=b
this.c=c},
du:function du(a,b,c){this.a=a
this.b=b
this.c=c},
h4:function h4(){},
h3:function h3(){},
dD:function dD(a,b,c){this.a=a
this.b=b
this.c=c},
h5:function h5(a){this.a=a},
h6:function h6(){},
dT:function dT(a,b,c){this.a=a
this.b=b
this.c=c},
iz:function iz(){},
iy:function iy(a){this.a=a},
ds:function ds(a,b,c){this.a=a
this.b=b
this.c=c},
h_:function h_(){},
fY:function fY(a){this.a=a},
fZ:function fZ(a){this.a=a},
dt:function dt(a,b,c){this.a=a
this.b=b
this.c=c},
h1:function h1(){},
h0:function h0(a){this.a=a},
h2:function h2(a){this.a=a},
cC:function cC(){},
iu:function iu(){},
iv:function iv(a){this.a=a},
c5:function c5(a,b,c){this.a=a
this.b=b
this.c=c},
eo:function eo(a){this.a=a},
ep:function ep(a){this.a=a},
en:function en(a){this.a=a},
ek:function ek(){},
el:function el(a,b){this.a=a
this.b=b},
em:function em(a){this.a=a},
c8:function c8(a,b,c){this.a=a
this.b=b
this.c=c},
eV:function eV(){},
eU:function eU(){},
eQ:function eQ(a){this.a=a},
eR:function eR(){},
eO:function eO(){},
eS:function eS(){},
eT:function eT(){},
eM:function eM(){},
eN:function eN(a){this.a=a},
eP:function eP(a){this.a=a},
dG:function dG(a,b,c){this.a=a
this.b=b
this.c=c},
hM:function hM(){},
hL:function hL(){},
hN:function hN(a){this.a=a},
hJ:function hJ(a){this.a=a},
hI:function hI(a){this.a=a},
hK:function hK(a){this.a=a},
hO:function hO(a){this.a=a},
dI:function dI(a,b,c){this.a=a
this.b=b
this.c=c},
hP:function hP(){},
ct:function ct(a,b,c){this.a=a
this.b=b
this.c=c},
hR:function hR(a){this.a=a},
hS:function hS(){},
hT:function hT(a){this.a=a},
hV:function hV(a){this.a=a},
hU:function hU(){},
hQ:function hQ(a,b){this.a=a
this.b=b},
hW:function hW(a){this.a=a},
hX:function hX(){},
cA:function cA(){},
it:function it(){},
iq:function iq(a,b){this.a=a
this.b=b},
is:function is(a){this.a=a},
ir:function ir(a){this.a=a},
mJ(a,b){var s=new A.fK()
s.dV(a,b)
return s},
fK:function fK(){this.a=$},
fL:function fL(){},
fO:function fO(a){this.a=a},
fM:function fM(a,b){this.a=a
this.b=b},
fN:function fN(a){this.a=a},
oX(a){var s,r,q=a.length
if(q<2)return A.a7(q,0,!1,t.S)
s=A.b([],t.t)
for(r=0;r<q;++r)s.push(A.nM(a,r))
return s},
nM(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f
if(!(b<a.length))return A.a(a,b)
s=a[b]
for(r=s.b,q=s.d,p=s.a,o=!q,n=0,m=0;l=a.length,m<l;++m){if(m===b)continue
k=a[m]
l=Math.pow(10,(k.a-p)/400)
if(q&&!k.d)j=0
else{j=1
if(!(k.d&&o)){i=k.b
if(r<i)i=j
else i=r===i?0.5:0
j=i}}n+=j-1/(1+l)}r=s.c
if(r<10)h=56
else h=r<40?36:24
g=h*(0.85+0.05*Math.min(l,8))*n/(l-1)
f=B.j.aM(q?g-10:g)
return p+f<0?-p:f},
dJ:function dJ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
l2(a,b,c,d,e,f,g,h,i,j){var s=A.b([],t.d),r=t.N,q=A.b([],t.cA),p=A.b([],t.X),o=A.b([],t.gP),n=A.b([],t.ej),m=$.lT()
return new A.hY(e,b,c,j,a,m,f,g,d,i,s,B.aj,A.E(r),q,p,o,A.D(r,t.dy),A.D(r,t.L),A.D(r,t.S),n)},
n7(a,b,c,d){var s,r,q,p,o,n,m=t.f,l=A.l2(b,A.v(a.h(0,"code")),A.dL(m.a(a.h(0,"cfg"))),12e3,c,A.a1(a.h(0,"pub")),A.a1(a.h(0,"rk")),null,15e3,d),k=b.$0(),j=k-A.d(a.h(0,"now")),i=l.Q,h=A.b([],t.d)
for(s=J.C(t.j.a(a.h(0,"m")));s.m();){r=m.a(s.gn())
q=new A.as(A.v(r.h(0,"id")),A.v(r.h(0,"n")),A.a1(r.h(0,"bot")))
q.d=A.v(r.h(0,"av"))
q.e=A.v(r.h(0,"fr"))
q.f=A.v(r.h(0,"ti"))
q.r=A.v(r.h(0,"bk"))
q.w=A.d(r.h(0,"lv"))
q.x=A.d(r.h(0,"rt"))
q.y=A.d(r.h(0,"gm"))
q.z=A.a1(r.h(0,"on"))
q.Q=A.a1(r.h(0,"sp"))
q.as=A.a1(r.h(0,"lf"))
q.ax=A.a1(r.h(0,"au"))
q.at=A.a1(r.h(0,"rd"))
r=A.lo(r.h(0,"aw"))
q.ay=r===!0
h.push(q)}B.a.E(i,h)
l.sdP(A.b_(B.bU,A.v(a.h(0,"st")),t.f5))
l.ax=A.v(a.h(0,"gid"))
l.ay=A.d(a.h(0,"start"))+j
l.cx=A.d(a.h(0,"seq"))+1000
l.db=A.d(a.h(0,"cs"))+100
l.dy=A.d(a.h(0,"es"))+100
l.k1=A.d(a.h(0,"bots"))
l.id=A.d(a.h(0,"next"))+j
h=A.b([],t.s)
s=t.g.a(a.h(0,"ban"))
s=J.C(s==null?B.r:s)
while(s.m())h.push(A.v(s.gn()))
l.ch.E(0,h)
for(h=i.length,p=0;p<h;++p)i[p].ch=k
if(a.h(0,"state")!=null){o=A.mI(m.a(a.h(0,"state")))
o.CW+=j
o.cx+=j
for(m=o.b,i=m.length,p=0;p<i;++p){n=m[p]
h=n.y
if(h>0)n.y=h+j}l.at=A.jT(o,l.f)}return l},
oQ(a){return A.p_(a,$.m3(),t.ey.a(t.gQ.a(new A.jw())),null)},
b2:function b2(a,b){this.a=a
this.b=b},
as:function as(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d="fox"
_.e="plain"
_.f="rookie"
_.r="classic"
_.w=1
_.x=1000
_.y=0
_.z=!0
_.ay=_.ax=_.at=_.as=_.Q=!1
_.ch=0},
hY:function hY(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=null
_.Q=k
_.as=l
_.at=null
_.ax=""
_.ay=0
_.ch=m
_.CW=n
_.cx=0
_.cy=o
_.db=0
_.dx=p
_.dy=0
_.fr=q
_.fx=r
_.fy=s
_.go=a0
_.k1=_.id=0},
i9:function i9(){},
i2:function i2(){},
i3:function i3(){},
i4:function i4(){},
i5:function i5(){},
i_:function i_(){},
hZ:function hZ(a){this.a=a},
i1:function i1(){},
i0:function i0(a){this.a=a},
i8:function i8(){},
i6:function i6(){},
i7:function i7(a){this.a=a},
jw:function jw(){},
c_(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=null,g="notPlayable"
if(b.length===0)return"empty"
s=A.l(b)
if(new A.B(b,s.i("c(1)").a(new A.ja()),s.i("B<1,c>")).au(0).a!==b.length)return"duplicate"
r=a.e
if(r!=null&&r.a!==0&&!B.a.G(b,new A.jb(r)))return"mustUseDrawn"
q=a.a
A:{p=q.a.c
if(B.m===p||B.y===p)return A.ls(a,b)
if(B.C===p)return A.nJ(a,b)
if(B.D===p||B.o===p||B.z===p||B.A===p||B.p===p||B.q===p||B.B===p||B.u===p||B.v===p||B.w===p||B.n===p||B.x===p)return g
break A}o=B.a.gp(b)
if(B.a.G(b,new A.jc())){if(b.length>1)return"powerAlone"
if(a.d)return"silence"
if(J.M(a.b)>1&&!q.ax)return"powerInCombo"
return h}if(b.length>q.at)return"comboTooBig"
if(B.a.G(b,new A.jd(o)))return"comboMixed"
s=a.b
n=J.w(s)
if(n.gC(s))return h
if(b.length!==n.gl(s))return"comboSize"
m=n.gD(s)
l=o.c
k=a.am(l)
j=m.c
i=k>a.am(j)
if(n.gl(s)>1)return i?h:"comboHigher"
if(q.Q&&i)return h
if(q.z&&o.b==m.b)return h
if(q.as&&l===j)return h
return g},
cY(a){var s
if(a.f!=null){switch(a.c){case 2:s=B.b4
break
case 7:s=B.av
break
case 8:s=B.au
break
case 10:s=B.b3
break
case 14:s=B.ax
break
default:s=B.aw
break}return s}s=a.e
switch(s){case B.am:s=B.av
break
case B.al:s=B.ax
break
case B.a1:s=s!=null&&a.b==null
s=new A.aJ(a.c,!1,!1,!1,s)
break
case B.ak:s=B.au
break
case null:case void 0:s=B.aw
break
default:s=null}return s},
ls(a,b){var s,r,q,p,o,n=null,m="notPlayable"
if(b.length>1){if(a.a.a.c!==B.m)return"oneCard"
if(B.a.G(b,new A.iW(b)))return"sameNumber"
return B.a.G(b,new A.iX(a))?n:m}s=B.a.gp(b)
r=A.cY(s)
q=a.r
if(q>0){p=r.a
if(p===0)return"debt"
if(p!==q)return"noMix"
return a.a.p2.q(0,B.P)?n:"debt"}q=a.b
p=J.w(q)
if(p.gC(q)||r.e)return n
o=p.gD(q)
q=a.f
if(q>=0){p=s.b
p=p==null?n:p.a
if(p==null){p=s.f
p=p==null?n:p.a}if(p===q)return n}else if(s.b==o.b&&s.f==o.f)return n
if(s.e==o.e&&s.c===o.c)return n
return m},
nJ(a,b){var s,r
if(b.length>4)return"comboTooBig"
if(B.a.G(b,new A.iY(b)))return"comboMixed"
s=a.b
r=J.w(s)
if(r.gC(s))return null
if(b.length!==r.gl(s))return"comboSize"
return a.am(B.a.gp(b).c)>=a.am(r.gD(s).c)?null:"comboHigher"},
bA(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=A.b([],t.u),b=new A.jo(a,c)
for(s=a0.length,r=t.Y,q=0;q<a0.length;a0.length===s||(0,A.i)(a0),++q)b.$1(A.b([a0[q]],r))
s=a.a
p=s.a.c
o=p===B.m
if(o){n=A.D(t.S,t.v)
for(m=A.l(a0),l=m.i("j(1)").a(new A.jp()),k=B.a.gv(a0),m=new A.a4(k,l,m.i("a4<1>"));m.m();){l=k.gn()
j=l.c
i=n.h(0,j)
if(i==null){i=A.b([],r)
n.k(0,j,i)
j=i}else j=i
B.a.j(j,l)}for(m=n.$ti.i("am<2>"),l=m.i("j(e.E)").a(new A.jq()),k=new A.am(n,m).gv(0),m=new A.a4(k,l,m.i("a4<e.E>")),l=t.U;m.m();){j=k.gn()
i=J.aa(j)
h=i.Y(j,new A.jr(a))
if(h>=0){i=A.b([i.h(j,h)],r)
for(j=A.mK(j,0,l),g=J.C(j.a),f=j.b,j=new A.bh(g,f,A.r(j).i("bh<1>"));j.m();){e=j.c
e=e>=0?new A.a5(f+e,g.gn()):A.d_(A.Z())
if(e.a!==h)i.push(e.b)}b.$1(i)}}}m=!1
if(!o)if(p!==B.y)if(s.at>1){p=a.b
o=J.w(p)
p=o.gC(p)||o.gl(p)>1}else p=m
else p=m
else p=m
if(p){n=A.D(t.S,t.v)
for(p=A.l(a0),o=p.i("j(1)").a(new A.js()),m=B.a.gv(a0),p=new A.a4(m,o,p.i("a4<1>"));p.m();){o=m.gn()
l=o.c
k=n.h(0,l)
if(k==null){k=A.b([],r)
n.k(0,l,k)
l=k}else l=k
B.a.j(l,o)}for(p=new A.bk(n,n.r,n.e,n.$ti.i("bk<2>")),o=a.b,m=J.w(o),l=t.t,s=s.at;p.m();){k=p.d
if(m.gC(o)){j=A.b([],l)
for(h=2;h<=s;++h)j.push(h)
d=j}else d=A.b([m.gl(o)],l)
for(j=d.length,i=J.w(k),q=0;q<d.length;d.length===j||(0,A.i)(d),++q){h=d[q]
if(h<=i.gl(k))A.lt(k,h,0,A.b([],r),b)}}}return c},
lt(a,b,c,d,e){var s,r
if(d.length===b){s=A.m(d,t.U)
e.$1(s)
return}for(s=J.w(a),r=c;r<s.gl(a);){B.a.j(d,s.h(a,r));++r
A.lt(a,b,r,d,e)
if(0>=d.length)return A.a(d,-1)
d.pop()}},
e7(a,b){var s
t.U.a(a)
A.d(b)
s=a.c
return a.f.a===b?100+B.a.V(B.af,s):B.a.V(B.aN,s)},
ke(a,b){var s,r=a.f.a===b
switch(a.c){case 11:s=r?20:2
break
case 9:s=r?14:0
break
case 14:s=11
break
case 10:s=10
break
case 13:s=4
break
case 12:s=3
break
default:s=0
break}return s},
e8(a){var s=a.f
if(s===B.M)s=1
else s=s===B.N&&a.c===12?13:0
return s},
jG(a,b,c){var s,r,q,p,o=new A.jH(b,c,B.a.gp(a).f.a)
for(s=0,r=1;r<a.length;++r){q=o.$1(a[r])
if(!(s>=0&&s<a.length))return A.a(a,s)
p=o.$1(a[s])
if(typeof q!=="number")return q.bB()
if(typeof p!=="number")return A.by(p)
if(q>p)s=r}return s},
lF(a,b,c){var s,r,q,p,o,n,m,l,k={}
if(b.length===0||c<0)return a
s=B.a.gp(b).f.a
r=t.Y
q=A.b([],r)
for(p=a.length,o=0;o<a.length;a.length===p||(0,A.i)(a),++o){n=a[o]
if(n.f.a===s)q.push(n)}r=A.b([],r)
for(p=a.length,o=0;o<a.length;a.length===p||(0,A.i)(a),++o){n=a[o]
if(n.f.a===c)r.push(n)}k.a=-1
for(p=b.length,o=0;m=b.length,o<m;b.length===p||(0,A.i)(b),++o){n=b[o]
if(n.f.a===c){m=k.a
l=B.a.V(B.af,n.c)
k.a=Math.max(m,100+l)}}p=new A.j8(k,c)
if(s===c)return q.length===0?a:p.$1(q)
if(q.length!==0)return q
if(m>=2&&A.jG(b,c,A.kq())===b.length-2||r.length===0)return a
return p.$1(r)},
lG(a,b,c,d){var s,r,q,p,o=new A.jf()
if(b.length===0){if(d){s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.i)(a),++q){p=a[q]
if(p.f===B.ai&&p.c===2)s.push(p)}if(s.length!==0)return s}if(!c){s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.i)(a),++q){p=a[q]
if(p.f!==B.M)s.push(p)}if(s.length!==0)return s}return a}s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.i)(a),++q){p=a[q]
if(p.f==B.a.gp(b).f)s.push(p)}if(s.length!==0)return s
if(d&&B.a.G(a,o)){s=A.l(a)
r=s.i("n<1>")
s=A.m(new A.n(a,s.i("j(1)").a(o),r),r.i("e.E"))
return s}return a},
oL(a){t.U.a(a)
return a.f!=null&&a.c===0},
oS(a){var s,r,q,p,o,n,m=A.b([],t.Y)
for(s=J.aa(a),r=s.gv(a);r.m();){q=r.gn()
if(!(q.f!=null&&q.c===0))m.push(q)}if(m.length===0){m=A.b([],t.t)
for(s=s.gv(a);s.m();){s.gn()
m.push(0)}return m}if(B.a.X(m,new A.jz(m))){r=A.b([],t.t)
for(s=s.gv(a);s.m();){s.gn()
r.push(B.a.gp(m).c)}return r}p=s.Y(a,new A.jA())
o=s.h(a,p).c-p
m=A.b([],t.t)
for(n=0;n<s.gl(a);++n)m.push(o+n)
return m},
ec(a){var s
if(a===1)s=1
else if(a===14)s=11
else s=a>=10?10:a
return s},
bZ(a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=null,a3=J.w(a4)
if(a3.gl(a4)<3||a3.gl(a4)>14)return a2
s=t.Y
r=A.b([],s)
for(q=a3.gv(a4);q.m();){p=q.gn()
if(p.f!=null&&p.c===0)r.push(p)}q=A.b([],s)
for(p=a3.gv(a4);p.m();){o=p.gn()
if(!(o.f!=null&&o.c===0))q.push(o)}p=q.length
if(p<2||r.length>p)return a2
if(a3.gl(a4)<=4&&B.a.X(q,new A.j1(q))){if(new A.B(q,t.ft.a(new A.j2()),t.eI).au(0).a!==q.length)return a2
a3=A.m(q,t.U)
B.a.E(a3,r)
return a3}if(!B.a.X(q,new A.j3(q)))return a2
for(a3=[!1,!0],p=a3.length,o=t.U,n=0;n<p;++n){m=a3[n]
if(m&&!B.a.G(q,new A.j4()))continue
l=new A.j7(m)
k=A.m(q,o)
B.a.R(k,new A.j5(l))
j=A.l(k)
if(new A.B(k,j.i("c(1)").a(l),j.i("B<1,c>")).au(0).a!==k.length)continue
i=l.$1(B.a.gD(k))
h=l.$1(B.a.gp(k))
if(typeof i!=="number")return i.b1()
if(typeof h!=="number")return A.by(h)
g=i-h+1-k.length
i=r.length
if(g>i)continue
f=i-g
e=l.$1(B.a.gp(k))
d=l.$1(B.a.gD(k))
c=Math.min(f,(m?13:14)-d)
d+=c
e-=f-c
if(e<1)continue
b=A.b([],s)
for(a3=j.i("j(1)"),j=j.i("n<1>"),a=e,a0=0;a<=d;++a){s=A.dk(new A.n(k,a3.a(new A.j6(l,a)),j),o)
if(s==null){a1=a0+1
if(!(a0<r.length))return A.a(r,a0)
s=r[a0]
a0=a1}B.a.j(b,s)}return b}return a2},
jx(a){return B.a.U(A.oS(a),0,new A.jy(),t.S)},
c1(a,b){var s
if(b<0||b>=7)return-1
for(s=5;s>=0;--s){if(!(s<a.length))return A.a(a,s)
if(J.z(a[s],b)===0)return s}return-1},
kp(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!(b>=0&&b<a.length))return A.a(a,b)
s=J.z(a[b],c)
if(s===0)return B.aL
for(r=t.n,q=0;q<4;++q){p=B.W[q]
o=p.a
n=p.b
m=A.b([new A.a5(b,c)],r)
for(l=0;l<2;++l){k=B.ac[l]
p=o*k
j=b+p
i=n*k
h=c+i
for(;;){g=!1
if(j>=0)if(j<6)if(h>=0)if(h<7){if(!(j<a.length))return A.a(a,j)
g=J.z(a[j],h)===s}if(!g)break
B.a.j(m,new A.a5(j,h))
j+=p
h+=i}}if(m.length>=4)return m}return B.aL},
cz:function cz(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
ja:function ja(){},
jb:function jb(a){this.a=a},
jc:function jc(){},
jd:function jd(a){this.a=a},
aJ:function aJ(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
iW:function iW(a){this.a=a},
iX:function iX(a){this.a=a},
iY:function iY(a){this.a=a},
jo:function jo(a,b){this.a=a
this.b=b},
jp:function jp(){},
jq:function jq(){},
jr:function jr(a){this.a=a},
js:function js(){},
jH:function jH(a,b,c){this.a=a
this.b=b
this.c=c},
j8:function j8(a,b){this.a=a
this.b=b},
jf:function jf(){},
jz:function jz(a){this.a=a},
jA:function jA(){},
j1:function j1(a){this.a=a},
j2:function j2(){},
j3:function j3(a){this.a=a},
j4:function j4(){},
j7:function j7(a){this.a=a},
j5:function j5(a){this.a=a},
j6:function j6(a,b){this.a=a
this.b=b},
jy:function jy(){},
kY(a){var s=J.w(a)
return new A.bO(A.b_(B.Q,A.v(s.h(a,0)),t.a),A.d(s.h(a,1)),A.d(s.h(a,2)),A.d(s.h(a,3)))},
T(a){var s,r=A.b([],t.t)
t.g.a(a)
s=J.C(a==null?B.r:a)
while(s.m())r.push(A.d(s.gn()))
return r},
jU(a,b){var s=t.Y,r=t.u,q=t.S,p=t.p,o=t.t
return new A.fG(a,b,A.b([],s),A.b([],s),A.b([],r),A.E(q),A.E(q),B.h,A.b([],p),A.b([],o),A.b([],o),A.b([],o),A.b([],r),A.E(q),A.E(q),A.b([],p),A.b([],o),A.b([],o),A.D(t.N,q))},
mI(a){var s,r,q,p,o,n,m,l,k,j=null,i=t.f,h=A.dL(i.a(a.h(0,"cfg"))),g=A.b([],t.c)
for(s=t.j,r=J.C(s.a(a.h(0,"pl"))),q=t.N,p=t.S,o=t.Y,n=t.fF;r.m();){m=i.a(r.gn())
l=new A.aQ(A.v(m.h(0,"id")),A.d(m.h(0,"tm")),A.b([],o),A.D(q,p))
l.saB(A.be(m.h(0,"hand")))
l.d=A.d(m.h(0,"rank"))
l.e=A.d(m.h(0,"el"))
l.f=A.d(m.h(0,"pts"))
l.r=A.d(m.h(0,"f"))
l.w=A.d(m.h(0,"lr"))
l.x=A.a1(m.h(0,"pc"))
l.y=A.d(m.h(0,"w"))
l.z=A.d(m.h(0,"fr"))
l.Q=A.d(m.h(0,"to"))
k=A.D(q,p)
m=n.a(m.h(0,"st"))
m=m==null?j:m.b_(0,q,p)
if(m!=null)k.E(0,m)
l.sdO(k)
g.push(l)}i=A.jU(h,g)
i.saA(A.be(a.h(0,"draw")))
i.saH(A.be(a.h(0,"disc")))
h=t.u
g=A.b([],h)
r=t.g
o=r.a(a.h(0,"pile"))
o=J.C(o==null?B.r:o)
while(o.m())g.push(A.be(o.gn()))
i.saL(g)
i.f=a.h(0,"top")==null?j:A.fj(A.v(a.h(0,"top")))
i.r=A.d(a.h(0,"cur"))
i.w=A.d(a.h(0,"dir"))
i.x=A.d(a.h(0,"last"))
g=A.T(a.h(0,"passed"))
i.sar(A.aB(g,A.l(g).c))
g=A.T(a.h(0,"drawn"))
i.saI(A.aB(g,A.l(g).c))
i.sfb(A.b_(B.aI,A.v(a.h(0,"ph")),t.R))
i.as=a.h(0,"pend")==null?j:A.kY(s.a(a.h(0,"pend")))
g=t.p
s=A.b([],g)
o=r.a(a.h(0,"ex"))
o=J.C(o==null?B.r:o)
while(o.m())s.push(A.T(o.gn()))
i.sc6(s)
i.ax=A.d(a.h(0,"r"))
i.ay=A.d(a.h(0,"tn"))
i.ch=A.d(a.h(0,"v"))
i.CW=A.d(a.h(0,"dl"))
i.cx=A.d(a.h(0,"rdl"))
i.cy=A.d(a.h(0,"rev"))
i.db=A.d(a.h(0,"sil"))
i.dx=A.d(a.h(0,"rush"))
i.dy=A.a1(a.h(0,"dbl"))
i.fr=A.d(a.h(0,"ef"))
i.sbv(A.T(a.h(0,"ord")))
i.sdu(A.T(a.h(0,"fall")))
s=A.ai(a.h(0,"ask"))
i.go=s==null?-1:s
s=A.ai(a.h(0,"debt"))
i.id=s==null?0:s
s=A.ai(a.h(0,"dv"))
i.k1=s==null?0:s
s=A.ai(a.h(0,"clm"))
i.k2=s==null?0:s
i.sdt(A.T(a.h(0,"dead")))
h=A.b([],h)
s=r.a(a.h(0,"fr"))
s=J.C(s==null?B.r:s)
while(s.m())h.push(A.be(s.gn()))
i.sbe(h)
h=A.T(a.h(0,"fd"))
i.sbd(A.aB(h,A.l(h).c))
h=A.T(a.h(0,"wt"))
i.sbg(A.aB(h,A.l(h).c))
g=A.b([],g)
h=r.a(a.h(0,"hz"))
h=J.C(h==null?B.r:h)
while(h.m())g.push(A.T(h.gn()))
i.saC(g)
h=A.ai(a.h(0,"die"))
i.p3=h==null?0:h
i.saS(A.T(a.h(0,"sc")))
i.sbr(A.T(a.h(0,"dp")))
h=A.D(q,p)
n=n.a(a.h(0,"inf"))
g=n==null?j:n.b_(0,q,p)
if(g!=null)h.E(0,g)
i.sdv(h)
return i},
jV(c2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7=null,b8=A.d(c2.h(0,"me")),b9=t.f,c0=A.dL(b9.a(c2.h(0,"cfg"))),c1=A.b([],t.cO)
for(s=t.j,r=J.C(s.a(c2.h(0,"pl"))),q=t.N,p=t.S,o=t.fF;r.m();){n=b9.a(r.gn())
m=A.v(n.h(0,"id"))
l=A.d(n.h(0,"tm"))
k=A.d(n.h(0,"n"))
j=A.d(n.h(0,"rank"))
i=A.d(n.h(0,"el"))
h=A.d(n.h(0,"pts"))
g=A.d(n.h(0,"f"))
f=A.d(n.h(0,"lr"))
A.a1(n.h(0,"w"))
n=o.a(n.h(0,"st"))
n=n==null?b7:n.b_(0,q,p)
if(n!=null)A.D(q,p).E(0,n)
c1.push(new A.bo(m,l,k,j,i,h,g,f))}b9=A.be(c2.h(0,"hand"))
r=A.d(c2.h(0,"draw"))
n=A.be(c2.h(0,"seen"))
m=A.b([],t.u)
l=t.g
k=l.a(c2.h(0,"pile"))
k=J.C(k==null?B.r:k)
while(k.m())m.push(A.be(k.gn()))
if(c2.h(0,"top")!=null)A.fj(A.v(c2.h(0,"top")))
k=A.d(c2.h(0,"cur"))
j=A.d(c2.h(0,"dir"))
i=A.d(c2.h(0,"last"))
h=A.T(c2.h(0,"passed"))
h=A.aB(h,A.l(h).c)
g=A.T(c2.h(0,"drawn"))
g=A.aB(g,A.l(g).c)
f=A.a1(c2.h(0,"drew"))
A.a1(c2.h(0,"pc"))
e=A.b_(B.aI,A.v(c2.h(0,"ph")),t.R)
d=c2.h(0,"pend")==null?b7:A.kY(s.a(c2.h(0,"pend")))
c=t.p
b=A.b([],c)
a=l.a(c2.h(0,"ex"))
a=J.C(a==null?B.r:a)
while(a.m())b.push(A.T(a.gn()))
a=A.d(c2.h(0,"r"))
a0=A.d(c2.h(0,"tn"))
A.d(c2.h(0,"v"))
A.d(c2.h(0,"left"))
A.d(c2.h(0,"rleft"))
a1=A.d(c2.h(0,"rev"))
a2=A.d(c2.h(0,"sil"))
A.d(c2.h(0,"rush"))
a3=A.a1(c2.h(0,"dbl"))
a4=A.T(c2.h(0,"ord"))
A.T(c2.h(0,"fall"))
a5=A.ai(c2.h(0,"ask"))
if(a5==null)a5=-1
a6=A.ai(c2.h(0,"debt"))
if(a6==null)a6=0
a7=A.ai(c2.h(0,"dv"))
if(a7==null)a7=0
a8=A.ai(c2.h(0,"clm"))
if(a8==null)a8=0
A.T(c2.h(0,"dead"))
a9=A.T(c2.h(0,"sz"))
b0=A.b([],t.fq)
b1=l.a(c2.h(0,"fr"))
b1=J.C(b1==null?B.r:b1)
b2=t.bS
while(b1.m()){b3=b1.gn()
b4=A.b([],b2)
for(b5=J.C(s.a(b3));b5.m();){b6=A.v(b5.gn())
b4.push(b6.length===0?b7:A.fj(b6))}b0.push(b4)}s=A.T(c2.h(0,"wt"))
s=A.aB(s,A.l(s).c)
c=A.b([],c)
l=l.a(c2.h(0,"hz"))
l=J.C(l==null?B.r:l)
while(l.m())c.push(A.T(l.gn()))
l=A.ai(c2.h(0,"die"))
if(l==null)l=0
A.T(c2.h(0,"sc"))
A.T(c2.h(0,"dp"))
b1=A.D(q,p)
o=o.a(c2.h(0,"inf"))
q=o==null?b7:o.b_(0,q,p)
if(q!=null)b1.E(0,q)
return new A.fI(b8,c0,c1,b9,r,n,m,k,j,i,h,g,f,e,d,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,s,c,l,b1)},
aC:function aC(a,b){this.a=a
this.b=b},
aQ:function aQ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.w=_.r=_.f=_.e=_.d=0
_.x=!1
_.Q=_.z=_.y=0
_.as=d},
bO:function bO(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
fG:function fG(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null
_.r=0
_.w=1
_.x=-1
_.y=f
_.z=g
_.Q=h
_.as=null
_.at=i
_.dx=_.db=_.cy=_.cx=_.CW=_.ch=_.ay=_.ax=0
_.dy=!1
_.fr=0
_.fx=j
_.fy=k
_.go=-1
_.k2=_.k1=_.id=0
_.k3=l
_.k4=m
_.ok=n
_.p1=o
_.p2=p
_.p3=0
_.p4=q
_.R8=r
_.RG=s},
fH:function fH(a){this.a=a},
bo:function bo(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
fI:function fI(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.x=h
_.y=i
_.z=j
_.Q=k
_.as=l
_.at=m
_.ay=n
_.ch=o
_.CW=p
_.cx=q
_.cy=r
_.fr=s
_.fx=a0
_.go=a1
_.id=a2
_.k2=a3
_.k3=a4
_.k4=a5
_.ok=a6
_.p2=a7
_.p3=a8
_.p4=a9
_.R8=b0
_.RG=b1
_.to=b2
_.x1=$},
fJ:function fJ(a){this.a=a},
f:function f(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
oO(){var s,r,q={}
q.a=null
s=A.iU(v.G.self)
q=new A.jt(q,new A.ju())
if(typeof q=="function")A.d_(A.c3("Attempting to rewrap a JS function."))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.nI,q)
r[$.kt()]=q
s.onmessage=r},
ju:function ju(){},
jt:function jt(a,b){this.a=a
this.b=b},
lQ(a){return v.mangledGlobalNames[a]},
p1(a){throw A.S(A.kS(a),new Error())},
ef(){throw A.S(A.mV(""),new Error())},
p3(){throw A.S(A.mU(""),new Error())},
p2(){throw A.S(A.kS(""),new Error())},
nI(a,b,c){t.Z.a(a)
if(A.d(c)>=1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.jY.prototype={}
J.dj.prototype={
a9(a,b){return a===b},
gN(a){return A.cs(a)},
t(a){return"Instance of '"+A.dH(a)+"'"},
gW(a){return A.aX(A.ka(this))}}
J.dm.prototype={
t(a){return String(a)},
gN(a){return a?519018:218159},
gW(a){return A.aX(t.y)},
$iG:1,
$ij:1}
J.cc.prototype={
a9(a,b){return null==b},
t(a){return"null"},
gN(a){return 0},
$iG:1}
J.ce.prototype={$iR:1}
J.b0.prototype={
gN(a){return 0},
t(a){return String(a)}}
J.dF.prototype={}
J.br.prototype={}
J.aO.prototype={
t(a){var s=a[$.lS()]
if(s==null)s=a[$.kt()]
if(s==null)return this.dT(a)
return"JavaScript function for "+J.aY(s)},
$iaM:1}
J.bK.prototype={
gN(a){return 0},
t(a){return String(a)}}
J.bL.prototype={
gN(a){return 0},
t(a){return String(a)}}
J.u.prototype={
bq(a,b){return new A.aK(a,A.l(a).i("@<1>").L(b).i("aK<1,2>"))},
j(a,b){A.l(a).c.a(b)
a.$flags&1&&A.a2(a,29)
a.push(b)},
Z(a,b){a.$flags&1&&A.a2(a,"removeAt",1)
if(b<0||b>=a.length)throw A.h(A.k3(b,null))
return a.splice(b,1)[0]},
f1(a,b,c){var s
A.l(a).c.a(c)
a.$flags&1&&A.a2(a,"insert",2)
s=a.length
if(b>s)throw A.h(A.k3(b,null))
a.splice(b,0,c)},
f2(a,b,c){var s,r
A.l(a).i("e<1>").a(c)
a.$flags&1&&A.a2(a,"insertAll",2)
A.n5(b,0,a.length,"index")
if(!t.Q.b(c))c=J.m9(c)
s=J.M(c)
a.length=a.length+s
r=b+s
this.cf(a,r,a.length,a,b)
this.dL(a,b,r,c)},
fd(a){a.$flags&1&&A.a2(a,"removeLast",1)
if(a.length===0)throw A.h(A.ea(a,-1))
return a.pop()},
H(a,b){var s
a.$flags&1&&A.a2(a,"remove",1)
for(s=0;s<a.length;++s)if(J.H(a[s],b)){a.splice(s,1)
return!0}return!1},
ak(a,b){A.l(a).i("j(1)").a(b)
a.$flags&1&&A.a2(a,16)
this.d5(a,b,!0)},
d5(a,b,c){var s,r,q,p,o
A.l(a).i("j(1)").a(b)
s=[]
r=a.length
for(q=0;q<r;++q){p=a[q]
if(!b.$1(p))s.push(p)
if(a.length!==r)throw A.h(A.K(a))}o=s.length
if(o===r)return
this.sl(a,o)
for(q=0;q<s.length;++q)a[q]=s[q]},
cd(a,b){var s=A.l(a)
return new A.n(a,s.i("j(1)").a(b),s.i("n<1>"))},
E(a,b){var s
A.l(a).i("e<1>").a(b)
a.$flags&1&&A.a2(a,"addAll",2)
if(Array.isArray(b)){this.e_(a,b)
return}for(s=J.C(b);s.m();)a.push(s.gn())},
e_(a,b){var s,r
t.o.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.h(A.K(a))
for(r=0;r<s;++r)a.push(b[r])},
aG(a){a.$flags&1&&A.a2(a,"clear","clear")
a.length=0},
a2(a,b){var s,r
A.l(a).i("~(1)").a(b)
s=a.length
for(r=0;r<s;++r){b.$1(a[r])
if(a.length!==s)throw A.h(A.K(a))}},
dA(a,b,c){var s=A.l(a)
return new A.B(a,s.L(c).i("1(2)").a(b),s.i("@<1>").L(c).i("B<1,2>"))},
aJ(a,b){var s,r=A.a7(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)this.k(r,s,A.x(a[s]))
return r.join(b)},
aa(a,b){return A.aE(a,b,null,A.l(a).c)},
ag(a,b){var s,r,q
A.l(a).i("1(1,1)").a(b)
s=a.length
if(s===0)throw A.h(A.Z())
if(0>=s)return A.a(a,0)
r=a[0]
for(q=1;q<s;++q){r=b.$2(r,a[q])
if(s!==a.length)throw A.h(A.K(a))}return r},
U(a,b,c,d){var s,r,q
d.a(b)
A.l(a).L(d).i("1(1,2)").a(c)
s=a.length
for(r=b,q=0;q<s;++q){r=c.$2(r,a[q])
if(a.length!==s)throw A.h(A.K(a))}return r},
bs(a,b){var s,r,q
A.l(a).i("j(1)").a(b)
s=a.length
for(r=0;r<s;++r){q=a[r]
if(b.$1(q))return q
if(a.length!==s)throw A.h(A.K(a))}throw A.h(A.Z())},
I(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
dQ(a,b){var s
if(b<0||b>a.length)throw A.h(A.aD(b,0,a.length,"start",null))
s=a.length
if(b===s)return A.b([],A.l(a))
return A.b(a.slice(b,s),A.l(a))},
gp(a){if(a.length>0)return a[0]
throw A.h(A.Z())},
gD(a){var s=a.length
if(s>0)return a[s-1]
throw A.h(A.Z())},
fe(a,b,c){a.$flags&1&&A.a2(a,18)
A.k4(b,c,a.length)
a.splice(b,c-b)},
cf(a,b,c,d,e){var s,r,q,p,o
A.l(a).i("e<1>").a(d)
a.$flags&2&&A.a2(a,5)
A.k4(b,c,a.length)
s=c-b
if(s===0)return
A.ar(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.d3(d,e).b0(0,!1)
q=0}p=J.w(r)
if(q+s>p.gl(r))throw A.h(A.mO())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.h(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.h(r,q+o)},
dL(a,b,c,d){return this.cf(a,b,c,d,0)},
G(a,b){var s,r
A.l(a).i("j(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.h(A.K(a))}return!1},
X(a,b){var s,r
A.l(a).i("j(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.h(A.K(a))}return!0},
R(a,b){var s,r,q,p,o,n=A.l(a)
n.i("c(1,1)?").a(b)
a.$flags&2&&A.a2(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.nW()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.bB()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.cX(b,2))
if(p>0)this.ev(a,p)},
cg(a){return this.R(a,null)},
ev(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
al(a,b){var s,r,q,p
a.$flags&2&&A.a2(a,"shuffle")
if(b==null)b=B.b2
s=a.length
while(s>1){r=b.B(s);--s
q=a.length
if(!(s<q))return A.a(a,s)
p=a[s]
if(!(r>=0&&r<q))return A.a(a,r)
a[s]=a[r]
a[r]=p}},
V(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return A.a(a,s)
if(J.H(a[s],b))return s}return-1},
q(a,b){var s
for(s=0;s<a.length;++s)if(J.H(a[s],b))return!0
return!1},
gC(a){return a.length===0},
ga7(a){return a.length!==0},
t(a){return A.jW(a,"[","]")},
b0(a,b){var s=A.b(a.slice(0),A.l(a))
return s},
aR(a){return this.b0(a,!0)},
au(a){return A.aB(a,A.l(a).c)},
gv(a){return new J.b9(a,a.length,A.l(a).i("b9<1>"))},
gN(a){return A.cs(a)},
gl(a){return a.length},
sl(a,b){a.$flags&1&&A.a2(a,"set length","change the length of")
if(b<0)throw A.h(A.aD(b,0,null,"newLength",null))
if(b>a.length)A.l(a).c.a(null)
a.length=b},
h(a,b){if(!(b>=0&&b<a.length))throw A.h(A.ea(a,b))
return a[b]},
k(a,b,c){A.l(a).c.a(c)
a.$flags&2&&A.a2(a)
if(!(b>=0&&b<a.length))throw A.h(A.ea(a,b))
a[b]=c},
Y(a,b){var s
A.l(a).i("j(1)").a(b)
if(0>=a.length)return-1
for(s=0;s<a.length;++s)if(b.$1(a[s]))return s
return-1},
f6(a,b){var s,r
A.l(a).i("j(1)").a(b)
s=a.length-1
if(s<0)return-1
for(r=s;r>=0;--r){if(!(r<a.length))return A.a(a,r)
if(b.$1(a[r]))return r}return-1},
$it:1,
$ie:1,
$ik:1}
J.dl.prototype={
fl(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.dH(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.fQ.prototype={}
J.b9.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.i(q)
throw A.h(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iJ:1}
J.bJ.prototype={
K(a,b){var s
A.lq(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gc8(b)
if(this.gc8(a)===s)return 0
if(this.gc8(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gc8(a){return a===0?1/a<0:a<0},
eN(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.h(A.bs(""+a+".ceil()"))},
aM(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.h(A.bs(""+a+".round()"))},
c5(a,b,c){if(B.c.K(b,c)>0)throw A.h(A.lD(b))
if(this.K(a,b)<0)return b
if(this.K(a,c)>0)return c
return a},
t(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gN(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
u(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
bC(a,b){if((a|0)===a)if(b>=1)return a/b|0
return this.dg(a,b)},
O(a,b){return(a|0)===a?a/b|0:this.dg(a,b)},
dg(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.h(A.bs("Result of truncating division is "+A.x(s)+": "+A.x(a)+" ~/ "+b))},
da(a,b){return b>31?0:a<<b>>>0},
dc(a,b){var s
if(a>0)s=this.eB(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
eB(a,b){return b>31?0:a>>>b},
gW(a){return A.aX(t.H)},
$iav:1,
$iA:1,
$iab:1}
J.bI.prototype={
dK(a){return-a},
gW(a){return A.aX(t.S)},
$iG:1,
$ic:1}
J.cd.prototype={
gW(a){return A.aX(t.i)},
$iG:1}
J.bi.prototype={
cj(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
ab(a,b,c){return a.substring(b,A.k4(b,c,a.length))},
b2(a,b){return this.ab(a,b,null)},
dF(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.mS(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.mT(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
bh(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.h(B.b1)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
fa(a,b,c){var s=b-a.length
if(s<=0)return a
return this.bh(c,s)+a},
V(a,b){var s=a.indexOf(b,0)
return s},
K(a,b){var s
A.v(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
t(a){return a},
gN(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gW(a){return A.aX(t.N)},
gl(a){return a.length},
$iG:1,
$iav:1,
$ihH:1,
$ip:1}
A.aU.prototype={
gv(a){return new A.c6(J.C(this.gai()),A.r(this).i("c6<1,2>"))},
gl(a){return J.M(this.gai())},
gC(a){return J.c2(this.gai())},
ga7(a){return J.eg(this.gai())},
aa(a,b){var s=A.r(this)
return A.jS(J.d3(this.gai(),b),s.c,s.y[1])},
I(a,b){return A.r(this).y[1].a(J.d2(this.gai(),b))},
gp(a){return A.r(this).y[1].a(J.au(this.gai()))},
gD(a){return A.r(this).y[1].a(J.kx(this.gai()))},
q(a,b){return J.d1(this.gai(),b)},
t(a){return J.aY(this.gai())}}
A.c6.prototype={
m(){return this.a.m()},
gn(){return this.$ti.y[1].a(this.a.gn())},
$iJ:1}
A.ba.prototype={
gai(){return this.a}}
A.cH.prototype={$it:1}
A.cG.prototype={
h(a,b){return this.$ti.y[1].a(J.z(this.a,b))},
k(a,b,c){var s=this.$ti
J.ah(this.a,b,s.c.a(s.y[1].a(c)))},
$it:1,
$ik:1}
A.aK.prototype={
bq(a,b){return new A.aK(this.a,this.$ti.i("@<1>").L(b).i("aK<1,2>"))},
gai(){return this.a}}
A.bb.prototype={
b_(a,b,c){return new A.bb(this.a,this.$ti.i("@<1,2>").L(b).L(c).i("bb<1,2,3,4>"))},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
H(a,b){return this.$ti.i("4?").a(this.a.H(0,b))},
a2(a,b){this.a.a2(0,new A.eJ(this,this.$ti.i("~(3,4)").a(b)))},
gaj(){var s=this.$ti
return A.jS(this.a.gaj(),s.c,s.y[2])},
gl(a){var s=this.a
return s.gl(s)},
gC(a){var s=this.a
return s.gC(s)}}
A.eJ.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.bM.prototype={
t(a){return"LateInitializationError: "+this.a}}
A.ip.prototype={}
A.t.prototype={}
A.P.prototype={
gv(a){var s=this
return new A.bl(s,s.gl(s),A.r(s).i("bl<P.E>"))},
gC(a){return this.gl(this)===0},
gp(a){if(this.gl(this)===0)throw A.h(A.Z())
return this.I(0,0)},
gD(a){var s=this
if(s.gl(s)===0)throw A.h(A.Z())
return s.I(0,s.gl(s)-1)},
q(a,b){var s,r=this,q=r.gl(r)
for(s=0;s<q;++s){if(J.H(r.I(0,s),b))return!0
if(q!==r.gl(r))throw A.h(A.K(r))}return!1},
aJ(a,b){var s,r,q,p=this,o=p.gl(p)
if(b.length!==0){if(o===0)return""
s=A.x(p.I(0,0))
if(o!==p.gl(p))throw A.h(A.K(p))
for(r=s,q=1;q<o;++q){r=r+b+A.x(p.I(0,q))
if(o!==p.gl(p))throw A.h(A.K(p))}return r.charCodeAt(0)==0?r:r}else{for(q=0,r="";q<o;++q){r+=A.x(p.I(0,q))
if(o!==p.gl(p))throw A.h(A.K(p))}return r.charCodeAt(0)==0?r:r}},
dw(a){return this.aJ(0,"")},
ag(a,b){var s,r,q,p=this
A.r(p).i("P.E(P.E,P.E)").a(b)
s=p.gl(p)
if(s===0)throw A.h(A.Z())
r=p.I(0,0)
for(q=1;q<s;++q){r=b.$2(r,p.I(0,q))
if(s!==p.gl(p))throw A.h(A.K(p))}return r},
aa(a,b){return A.aE(this,b,null,A.r(this).i("P.E"))},
au(a){var s,r=this,q=A.fW(A.r(r).i("P.E"))
for(s=0;s<r.gl(r);++s)q.j(0,r.I(0,s))
return q}}
A.cy.prototype={
ge8(){var s=J.M(this.a),r=this.c
if(r==null||r>s)return s
return r},
geC(){var s=J.M(this.a),r=this.b
if(r>s)return s
return r},
gl(a){var s,r=J.M(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
I(a,b){var s=this,r=s.geC()+b
if(b<0||r>=s.ge8())throw A.h(A.fP(b,s.gl(0),s,"index"))
return J.d2(s.a,r)},
aa(a,b){var s,r,q=this
A.ar(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.c9(q.$ti.i("c9<1>"))
return A.aE(q.a,s,r,q.$ti.c)},
b0(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.w(n),l=m.gl(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.kO(0,n):J.kN(0,n)}r=A.a7(s,m.I(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.a.k(r,q,m.I(n,o+q))
if(m.gl(n)<l)throw A.h(A.K(p))}return r},
aR(a){return this.b0(0,!0)}}
A.bl.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s,r=this,q=r.a,p=J.w(q),o=p.gl(q)
if(r.b!==o)throw A.h(A.K(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.I(q,s);++r.c
return!0},
$iJ:1}
A.bm.prototype={
gv(a){return new A.cj(J.C(this.a),this.b,A.r(this).i("cj<1,2>"))},
gl(a){return J.M(this.a)},
gC(a){return J.c2(this.a)},
gp(a){return this.b.$1(J.au(this.a))},
gD(a){return this.b.$1(J.kx(this.a))},
I(a,b){return this.b.$1(J.d2(this.a,b))}}
A.bd.prototype={$it:1}
A.cj.prototype={
m(){var s=this,r=s.b
if(r.m()){s.a=s.c.$1(r.gn())
return!0}s.a=null
return!1},
gn(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iJ:1}
A.B.prototype={
gl(a){return J.M(this.a)},
I(a,b){return this.b.$1(J.d2(this.a,b))}}
A.n.prototype={
gv(a){return new A.a4(J.C(this.a),this.b,this.$ti.i("a4<1>"))}}
A.a4.prototype={
m(){var s,r
for(s=this.a,r=this.b;s.m();)if(r.$1(s.gn()))return!0
return!1},
gn(){return this.a.gn()},
$iJ:1}
A.cB.prototype={
gv(a){return new A.bq(J.C(this.a),this.b,this.$ti.i("bq<1>"))}}
A.bq.prototype={
m(){var s,r=this
if(r.c)return!1
s=r.a
if(!s.m()||!r.b.$1(s.gn())){r.c=!0
return!1}return!0},
gn(){if(this.c){this.$ti.c.a(null)
return null}return this.a.gn()},
$iJ:1}
A.aS.prototype={
aa(a,b){A.c4(b,"count",t.S)
A.ar(b,"count")
return new A.aS(this.a,this.b+b,A.r(this).i("aS<1>"))},
gv(a){var s=this.a
return new A.cw(s.gv(s),this.b,A.r(this).i("cw<1>"))}}
A.bG.prototype={
gl(a){var s=this.a,r=s.gl(s)-this.b
if(r>=0)return r
return 0},
aa(a,b){A.c4(b,"count",t.S)
A.ar(b,"count")
return new A.bG(this.a,this.b+b,this.$ti)},
$it:1}
A.cw.prototype={
m(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.m()
this.b=0
return s.m()},
gn(){return this.a.gn()},
$iJ:1}
A.c9.prototype={
gv(a){return B.aV},
gC(a){return!0},
gl(a){return 0},
gp(a){throw A.h(A.Z())},
gD(a){throw A.h(A.Z())},
I(a,b){throw A.h(A.aD(b,0,0,"index",null))},
q(a,b){return!1},
aa(a,b){A.ar(b,"count")
return this}}
A.ca.prototype={
m(){return!1},
gn(){throw A.h(A.Z())},
$iJ:1}
A.bg.prototype={
gl(a){return J.M(this.a)},
gC(a){return J.c2(this.a)},
ga7(a){return J.eg(this.a)},
gp(a){return new A.a5(this.b,J.au(this.a))},
I(a,b){return new A.a5(b+this.b,J.d2(this.a,b))},
q(a,b){var s,r,q=null,p=null,o=!1,n=b.a
if(A.a9(n)){A.d(n)
s=b.b
o=n>=this.b
p=s
q=n}if(o){if(typeof q!=="number")return q.b1()
o=J.d3(this.a,q-this.b)
r=o.gv(o)
return r.m()&&J.H(r.gn(),p)}return!1},
aa(a,b){A.c4(b,"count",t.S)
A.ar(b,"count")
return new A.bg(J.d3(this.a,b),b+this.b,A.r(this).i("bg<1>"))},
gv(a){return new A.bh(J.C(this.a),this.b,A.r(this).i("bh<1>"))}}
A.bF.prototype={
gD(a){var s,r=this.a,q=J.w(r),p=q.gl(r)
if(p<=0)throw A.h(A.Z())
s=q.gD(r)
if(p!==q.gl(r))throw A.h(A.K(this))
return new A.a5(p-1+this.b,s)},
q(a,b){var s,r,q,p=null,o=null,n=!1,m=b.a
if(A.a9(m)){A.d(m)
s=b.b
n=m>=this.b
o=s
p=m}if(n){if(typeof p!=="number")return p.b1()
r=p-this.b
n=this.a
q=J.w(n)
return r<q.gl(n)&&J.H(q.I(n,r),o)}return!1},
aa(a,b){A.c4(b,"count",t.S)
A.ar(b,"count")
return new A.bF(J.d3(this.a,b),this.b+b,this.$ti)},
$it:1}
A.bh.prototype={
m(){if(++this.c>=0&&this.a.m())return!0
this.c=-2
return!1},
gn(){var s=this.c
return s>=0?new A.a5(this.b+s,this.a.gn()):A.d_(A.Z())},
$iJ:1}
A.ad.prototype={}
A.bp.prototype={
gl(a){return J.M(this.a)},
I(a,b){var s=this.a,r=J.w(s)
return r.I(s,r.gl(s)-1-b)}}
A.cU.prototype={}
A.a5.prototype={$r:"+(1,2)",$s:1}
A.bT.prototype={$r:"+path,taken(1,2)",$s:2}
A.bU.prototype={$r:"+(1,2,3)",$s:3}
A.bD.prototype={
b_(a,b,c){var s=A.r(this)
return A.kU(this,s.c,s.y[1],b,c)},
gC(a){return this.gl(this)===0},
t(a){return A.k0(this)},
H(a,b){A.mr()},
$ia_:1}
A.c7.prototype={
gl(a){return this.b.length},
gcK(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
az(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.az(b))return null
return this.b[this.a[b]]},
a2(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gcK()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gaj(){return new A.cI(this.gcK(),this.$ti.i("cI<1>"))}}
A.cI.prototype={
gl(a){return this.a.length},
gC(a){return 0===this.a.length},
ga7(a){return 0!==this.a.length},
gv(a){var s=this.a
return new A.aV(s,s.length,this.$ti.i("aV<1>"))}}
A.aV.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iJ:1}
A.bf.prototype={
aW(){var s=this,r=s.$map
if(r==null){r=new A.bj(s.$ti.i("bj<1,2>"))
A.lI(s.a,r)
s.$map=r}return r},
h(a,b){return this.aW().h(0,b)},
a2(a,b){this.$ti.i("~(1,2)").a(b)
this.aW().a2(0,b)},
gaj(){var s=this.aW()
return new A.al(s,A.r(s).i("al<1>"))},
gl(a){return this.aW().a}}
A.bE.prototype={
j(a,b){A.r(this).c.a(b)
A.ms()}}
A.aL.prototype={
gl(a){return this.b},
gC(a){return this.b===0},
ga7(a){return this.b!==0},
gv(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.aV(s,s.length,r.$ti.i("aV<1>"))},
q(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.aN.prototype={
gl(a){return this.a.length},
gC(a){return this.a.length===0},
ga7(a){return this.a.length!==0},
gv(a){var s=this.a
return new A.aV(s,s.length,this.$ti.i("aV<1>"))},
aW(){var s,r,q,p,o=this,n=o.$map
if(n==null){n=new A.bj(o.$ti.i("bj<1,1>"))
for(s=o.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q){p=s[q]
n.k(0,p,p)}o.$map=n}return n},
q(a,b){return this.aW().az(b)}}
A.di.prototype={
a9(a,b){if(b==null)return!1
return b instanceof A.bH&&this.a.a9(0,b.a)&&A.ki(this)===A.ki(b)},
gN(a){return A.hG(this.a,A.ki(this),B.i,B.i,B.i,B.i)},
t(a){var s=B.a.aJ([A.aX(this.$ti.c)],", ")
return this.a.t(0)+" with "+("<"+s+">")}}
A.bH.prototype={
$2(a,b){return this.a.$1$2(a,b,this.$ti.y[0])},
$S(){return A.oK(A.je(this.a),this.$ti)}}
A.cv.prototype={}
A.iw.prototype={
ap(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.cr.prototype={
t(a){return"Null check operator used on a null value"}}
A.dp.prototype={
t(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.dS.prototype={
t(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.hF.prototype={
t(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.cO.prototype={
t(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$il6:1}
A.ac.prototype={
t(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.lR(r==null?"unknown":r)+"'"},
$iaM:1,
gfq(){return this},
$C:"$1",
$R:1,
$D:null}
A.d9.prototype={$C:"$0",$R:0}
A.da.prototype={$C:"$2",$R:2}
A.dP.prototype={}
A.dN.prototype={
t(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.lR(s)+"'"}}
A.bC.prototype={
a9(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.bC))return!1
return this.$_target===b.$_target&&this.a===b.a},
gN(a){return(A.ko(this.a)^A.cs(this.$_target))>>>0},
t(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.dH(this.a)+"'")}}
A.dM.prototype={
t(a){return"RuntimeError: "+this.a}}
A.aP.prototype={
gl(a){return this.a},
gC(a){return this.a===0},
gaj(){return new A.al(this,A.r(this).i("al<1>"))},
az(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.f3(a)},
f3(a){var s=this.d
if(s==null)return!1
return this.bf(this.cH(s,a),a)>=0},
E(a,b){A.r(this).i("a_<1,2>").a(b).a2(0,new A.fR(this))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.f4(b)},
f4(a){var s,r,q=this.d
if(q==null)return null
s=this.cH(q,a)
r=this.bf(s,a)
if(r<0)return null
return s[r].b},
k(a,b,c){var s,r,q,p,o,n,m=this,l=A.r(m)
l.c.a(b)
l.y[1].a(c)
if(typeof b=="string"){s=m.b
m.ck(s==null?m.b=m.bX():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=m.c
m.ck(r==null?m.c=m.bX():r,b,c)}else{q=m.d
if(q==null)q=m.d=m.bX()
p=m.bt(b)
o=q[p]
if(o==null)q[p]=[m.bE(b,c)]
else{n=m.bf(o,b)
if(n>=0)o[n].b=c
else o.push(m.bE(b,c))}}},
dD(a,b){var s,r,q=this,p=A.r(q)
p.c.a(a)
p.i("2()").a(b)
if(q.az(a)){s=q.h(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.k(0,a,r)
return r},
H(a,b){var s=this
if(typeof b=="string")return s.d4(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.d4(s.c,b)
else return s.f5(b)},
f5(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.bt(a)
r=n[s]
q=o.bf(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.dk(p)
if(r.length===0)delete n[s]
return p.b},
aG(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.bD()}},
a2(a,b){var s,r,q=this
A.r(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.h(A.K(q))
s=s.c}},
ck(a,b,c){var s,r=A.r(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.bE(b,c)
else s.b=c},
d4(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.dk(s)
delete a[b]
return s.b},
bD(){this.r=this.r+1&1073741823},
bE(a,b){var s=this,r=A.r(s),q=new A.fV(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.bD()
return q},
dk(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.bD()},
bt(a){return J.Q(a)&1073741823},
cH(a,b){return a[this.bt(b)]},
bf(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.H(a[r].a,b))return r
return-1},
t(a){return A.k0(this)},
bX(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ik_:1}
A.fR.prototype={
$2(a,b){var s=this.a,r=A.r(s)
s.k(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.r(this.a).i("~(1,2)")}}
A.fV.prototype={}
A.al.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.ci(s,s.r,s.e,this.$ti.i("ci<1>"))},
q(a,b){return this.a.az(b)}}
A.ci.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.h(A.K(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iJ:1}
A.am.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.bk(s,s.r,s.e,this.$ti.i("bk<1>"))}}
A.bk.prototype={
gn(){return this.d},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.h(A.K(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iJ:1}
A.cg.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.ch(s,s.r,s.e,this.$ti.i("ch<1,2>"))}}
A.ch.prototype={
gn(){var s=this.d
s.toString
return s},
m(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.h(A.K(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.b1(s.a,s.b,r.$ti.i("b1<1,2>"))
r.c=s.c
return!0}},
$iJ:1}
A.bj.prototype={
bt(a){return A.or(a)&1073741823},
bf(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.H(a[r].a,b))return r
return-1}}
A.jk.prototype={
$1(a){return this.a(a)},
$S:26}
A.jl.prototype={
$2(a,b){return this.a(a,b)},
$S:41}
A.jm.prototype={
$1(a){return this.a(A.v(a))},
$S:33}
A.ay.prototype={
t(a){return this.di(!1)},
di(a){var s,r,q,p,o,n=this.ec(),m=this.bR(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.l_(o):l+A.x(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
ec(){var s,r=this.$s
while($.iM.length<=r)B.a.j($.iM,null)
s=$.iM[r]
if(s==null){s=this.e6()
B.a.k($.iM,r,s)}return s},
e6(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=t.K,j=J.jX(l,k)
for(s=0;s<l;++s)j[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.a.k(j,q,r[s])}}j=A.mW(j,!1,k)
j.$flags=3
return j}}
A.bw.prototype={
bR(){return[this.a,this.b]},
a9(a,b){if(b==null)return!1
return b instanceof A.bw&&this.$s===b.$s&&J.H(this.a,b.a)&&J.H(this.b,b.b)},
gN(a){return A.hG(this.$s,this.a,this.b,B.i,B.i,B.i)}}
A.bS.prototype={
bR(){return[this.a,this.b,this.c]},
a9(a,b){var s=this
if(b==null)return!1
return b instanceof A.bS&&s.$s===b.$s&&J.H(s.a,b.a)&&J.H(s.b,b.b)&&J.H(s.c,b.c)},
gN(a){var s=this
return A.hG(s.$s,s.a,s.b,s.c,B.i,B.i)}}
A.dn.prototype={
t(a){return"RegExp/"+this.a+"/"+this.b.flags},
gcS(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.kQ(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
eI(a,b){return new A.dU(this,b,0)},
eb(a,b){var s,r=this.gcS()
if(r==null)r=A.iV(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.e3(s)},
$ihH:1,
$in6:1}
A.e3.prototype={
geX(){var s=this.b
return s.index+s[0].length},
h(a,b){var s=this.b
if(!(b<s.length))return A.a(s,b)
return s[b]},
$ick:1,
$icu:1}
A.dU.prototype={
gv(a){return new A.cF(this.a,this.b,this.c)}}
A.cF.prototype={
gn(){var s=this.d
return s==null?t.cz.a(s):s},
m(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.eb(l,s)
if(p!=null){m.d=p
o=p.geX()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){if(!(q>=0&&q<r))return A.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(n>=0))return A.a(l,n)
s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1},
$iJ:1}
A.bn.prototype={
gW(a){return B.ce},
dn(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
$iG:1,
$ibn:1}
A.co.prototype={
gc4(a){if(((a.$flags|0)&2)!==0)return new A.iS(a.buffer)
else return a.buffer}}
A.iS.prototype={
dn(a,b,c){var s=A.mX(this.a,b,c)
s.$flags=3
return s}}
A.cl.prototype={
gW(a){return B.cf},
$iG:1,
$ikI:1}
A.bN.prototype={
gl(a){return a.length},
$iak:1}
A.cm.prototype={
h(a,b){A.aW(b,a,a.length)
return a[b]},
k(a,b,c){A.lp(c)
a.$flags&2&&A.a2(a)
A.aW(b,a,a.length)
a[b]=c},
$it:1,
$ie:1,
$ik:1}
A.cn.prototype={
k(a,b,c){A.d(c)
a.$flags&2&&A.a2(a)
A.aW(b,a,a.length)
a[b]=c},
$it:1,
$ie:1,
$ik:1}
A.dv.prototype={
gW(a){return B.cg},
$iG:1}
A.dw.prototype={
gW(a){return B.ch},
$iG:1}
A.dx.prototype={
gW(a){return B.ci},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.dy.prototype={
gW(a){return B.cj},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.dz.prototype={
gW(a){return B.ck},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.dA.prototype={
gW(a){return B.cm},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.dB.prototype={
gW(a){return B.cn},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.cp.prototype={
gW(a){return B.co},
gl(a){return a.length},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.dC.prototype={
gW(a){return B.cp},
gl(a){return a.length},
h(a,b){A.aW(b,a,a.length)
return a[b]},
$iG:1}
A.cJ.prototype={}
A.cK.prototype={}
A.cL.prototype={}
A.cM.prototype={}
A.ax.prototype={
i(a){return A.cT(v.typeUniverse,this,a)},
L(a){return A.ll(v.typeUniverse,this,a)}}
A.dY.prototype={}
A.e5.prototype={
t(a){return A.ag(this.a,null)}}
A.dX.prototype={
t(a){return this.a}}
A.bV.prototype={}
A.iE.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:38}
A.iD.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:32}
A.iF.prototype={
$0(){this.a.$0()},
$S:16}
A.iG.prototype={
$0(){this.a.$0()},
$S:16}
A.cP.prototype={
dX(a,b){if(self.setTimeout!=null)self.setTimeout(A.cX(new A.iQ(this,b),0),a)
else throw A.h(A.bs("`setTimeout()` not found."))},
dY(a,b){if(self.setTimeout!=null)self.setInterval(A.cX(new A.iP(this,a,Date.now(),b),0),a)
else throw A.h(A.bs("Periodic timer."))},
$idQ:1}
A.iQ.prototype={
$0(){this.a.c=1
this.b.$0()},
$S:14}
A.iP.prototype={
$0(){var s,r=this,q=r.a,p=q.c+1,o=r.b
if(o>0){s=Date.now()-r.c
if(s>(p+1)*o)p=B.c.bC(s,o)}q.c=p
r.d.$1(q)},
$S:16}
A.az.prototype={
gn(){var s=this.b
return s==null?this.$ti.c.a(s):s},
ex(a,b){var s,r,q
a=A.d(a)
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
m(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.m()){o.b=s.gn()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.ex(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.lf
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=0
n=null
continue}if(2===q){m=0
n=null
continue}if(3===q){n=o.c
o.c=null
p=o.e
if(p==null||p.length===0){o.b=null
o.a=A.lf
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.h(A.k6("sync*"))}return!1},
fu(a){var s,r,q=this
if(a instanceof A.bx){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.a.j(r,q.a)
q.a=s
return 2}else{q.d=J.C(a)
return 2}},
$iJ:1}
A.bx.prototype={
gv(a){return new A.az(this.a(),this.$ti.i("az<1>"))}}
A.dV.prototype={}
A.iA.prototype={
fg(a,b,c){var s,r,q,p,o=this
c.i("~(0)").a(a)
c.a(b)
try{q=o.d7(o,a,b,t.r,c)
return q}catch(p){s=A.jI(p)
r=A.lK(p)
o.cJ(o,s,r)}},
eL(a,b,c){return new A.iC(this,this.d3(this,b.i("@<0>").L(c).i("1(2)").a(a),b,c),c,b)},
eM(a,b){return new A.iB(this,this.d3(this,b.i("~(0)").a(a),t.r,b),b)},
cJ(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.oe(b,c)
return}r=s.gfo()
q=r.gft()
p=$.bt
try{$.bt=q
s.f_(r,r.gem(),a,b,c)
$.bt=p}catch(m){o=A.jI(m)
n=A.lK(m)
$.bt=p
l=b===o?c:n
q.cJ(r,o,l)}},
d7(a,b,c,d,e){var s,r,q
d.i("@<0>").L(e).i("1(2)").a(b)
e.a(c)
r=$.bt
if(r===a)return b.$1(c)
s=r
$.bt=a
try{r=b.$1(c)
return r}finally{$.bt=s}q=null.gfo()
return null.f_(q,q.gem(),a,b,c)},
d3(a,b,c,d){c.i("@<0>").L(d).i("1(2)").a(b)
return b},
cu(a,b,c){t.F.a(c)
if(B.a3!==a)c=a.eL(c,t.r,t.aF)
return A.nu(b.a/1000|0,c)}}
A.iC.prototype={
$1(a){var s=this,r=s.c,q=s.a
return q.d7(q,s.b,r.a(a),s.d,r)},
$S(){return this.d.i("@<0>").L(this.c).i("1(2)")}}
A.iB.prototype={
$1(a){var s=this.c
return this.a.fg(this.b,s.a(a),s)},
$S(){return this.c.i("~(0)")}}
A.j0.prototype={
$0(){A.mv(this.a,this.b)},
$S:14}
A.aF.prototype={
gv(a){var s=this,r=new A.bu(s,s.r,A.r(s).i("bu<1>"))
r.c=s.e
return r},
gl(a){return this.a},
gC(a){return this.a===0},
ga7(a){return this.a!==0},
q(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.O.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.O.a(r[b])!=null}else return this.e7(b)},
e7(a){var s=this.d
if(s==null)return!1
return this.bQ(s[this.bJ(a)],a)>=0},
gp(a){var s=this.e
if(s==null)throw A.h(A.k6("No elements"))
return A.r(this).c.a(s.a)},
gD(a){var s=this.f
if(s==null)throw A.h(A.k6("No elements"))
return A.r(this).c.a(s.a)},
j(a,b){var s,r,q=this
A.r(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.cm(s==null?q.b=A.k7():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.cm(r==null?q.c=A.k7():r,b)}else return q.dZ(b)},
dZ(a){var s,r,q,p=this
A.r(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.k7()
r=p.bJ(a)
q=s[r]
if(q==null)s[r]=[p.bY(a)]
else{if(p.bQ(q,a)>=0)return!1
q.push(p.bY(a))}return!0},
H(a,b){if((b&1073741823)===b)return this.e4(this.c,b)
else return this.eu(b)},
eu(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.bJ(a)
r=n[s]
q=o.bQ(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.ct(p)
return!0},
cm(a,b){A.r(this).c.a(b)
if(t.O.a(a[b])!=null)return!1
a[b]=this.bY(b)
return!0},
e4(a,b){var s
if(a==null)return!1
s=t.O.a(a[b])
if(s==null)return!1
this.ct(s)
delete a[b]
return!0},
cQ(){this.r=this.r+1&1073741823},
bY(a){var s,r=this,q=new A.e2(A.r(r).c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.cQ()
return q},
ct(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.cQ()},
bJ(a){return J.Q(a)&1073741823},
bQ(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.H(a[r].a,b))return r
return-1},
$ikT:1}
A.e2.prototype={}
A.bu.prototype={
gn(){var s=this.d
return s==null?this.$ti.c.a(s):s},
m(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.h(A.K(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iJ:1}
A.y.prototype={
gv(a){return new A.bl(a,this.gl(a),A.aj(a).i("bl<y.E>"))},
I(a,b){return this.h(a,b)},
gC(a){return this.gl(a)===0},
ga7(a){return!this.gC(a)},
gp(a){if(this.gl(a)===0)throw A.h(A.Z())
return this.h(a,0)},
gD(a){if(this.gl(a)===0)throw A.h(A.Z())
return this.h(a,this.gl(a)-1)},
q(a,b){var s,r=this.gl(a)
for(s=0;s<r;++s){if(J.H(this.h(a,s),b))return!0
if(r!==this.gl(a))throw A.h(A.K(a))}return!1},
X(a,b){var s,r
A.aj(a).i("j(y.E)").a(b)
s=this.gl(a)
for(r=0;r<s;++r){if(!b.$1(this.h(a,r)))return!1
if(s!==this.gl(a))throw A.h(A.K(a))}return!0},
G(a,b){var s,r
A.aj(a).i("j(y.E)").a(b)
s=this.gl(a)
for(r=0;r<s;++r){if(b.$1(this.h(a,r)))return!0
if(s!==this.gl(a))throw A.h(A.K(a))}return!1},
cd(a,b){var s=A.aj(a)
return new A.n(a,s.i("j(y.E)").a(b),s.i("n<y.E>"))},
U(a,b,c,d){var s,r,q
d.a(b)
A.aj(a).L(d).i("1(1,y.E)").a(c)
s=this.gl(a)
for(r=b,q=0;q<s;++q){r=c.$2(r,this.h(a,q))
if(s!==this.gl(a))throw A.h(A.K(a))}return r},
aa(a,b){return A.aE(a,b,null,A.aj(a).i("y.E"))},
au(a){var s,r=A.fW(A.aj(a).i("y.E"))
for(s=0;s<this.gl(a);++s)r.j(0,this.h(a,s))
return r},
bq(a,b){return new A.aK(a,A.aj(a).i("@<y.E>").L(b).i("aK<1,2>"))},
Y(a,b){var s
A.aj(a).i("j(y.E)").a(b)
for(s=0;s<this.gl(a);++s)if(b.$1(this.h(a,s)))return s
return-1},
t(a){return A.jW(a,"[","]")}}
A.N.prototype={
b_(a,b,c){var s=A.r(this)
return A.kU(this,s.i("N.K"),s.i("N.V"),b,c)},
a2(a,b){var s,r,q,p=A.r(this)
p.i("~(N.K,N.V)").a(b)
for(s=this.gaj(),s=s.gv(s),p=p.i("N.V");s.m();){r=s.gn()
q=this.h(0,r)
b.$2(r,q==null?p.a(q):q)}},
ak(a,b){var s,r,q,p,o,n=this,m=A.r(n)
m.i("j(N.K,N.V)").a(b)
s=A.b([],m.i("u<N.K>"))
for(r=n.gaj(),r=r.gv(r),m=m.i("N.V");r.m();){q=r.gn()
p=n.h(0,q)
if(b.$2(q,p==null?m.a(p):p))B.a.j(s,q)}for(m=s.length,o=0;o<s.length;s.length===m||(0,A.i)(s),++o)n.H(0,s[o])},
gl(a){var s=this.gaj()
return s.gl(s)},
gC(a){var s=this.gaj()
return s.gC(s)},
t(a){return A.k0(this)},
$ia_:1}
A.fX.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.x(a)
r.a=(r.a+=s)+": "
s=A.x(b)
r.a+=s},
$S:19}
A.aR.prototype={
gC(a){return this.gl(this)===0},
ga7(a){return this.gl(this)!==0},
E(a,b){var s
for(s=J.C(A.r(this).i("e<1>").a(b));s.m();)this.j(0,s.gn())},
eO(a){var s,r,q
for(s=A.lb(a,a.r,A.r(a).c),r=s.$ti.c;s.m();){q=s.d
if(!this.q(0,q==null?r.a(q):q))return!1}return!0},
t(a){return A.jW(this,"{","}")},
aa(a,b){return A.l5(this,b,A.r(this).c)},
gp(a){var s=this.gv(this)
if(!s.m())throw A.h(A.Z())
return s.gn()},
gD(a){var s,r=this.gv(this)
if(!r.m())throw A.h(A.Z())
do s=r.gn()
while(r.m())
return s},
I(a,b){var s,r
A.ar(b,"index")
s=this.gv(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.h(A.fP(b,b-r,this,"index"))},
$it:1,
$ie:1,
$ib3:1}
A.cN.prototype={}
A.e0.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.eq(b):s}},
gl(a){return this.b==null?this.c.a:this.b5().length},
gC(a){return this.gl(0)===0},
gaj(){if(this.b==null){var s=this.c
return new A.al(s,A.r(s).i("al<1>"))}return new A.e1(this)},
az(a){if(this.b==null)return this.c.az(a)
if(typeof a!="string")return!1
return Object.prototype.hasOwnProperty.call(this.a,a)},
H(a,b){if(this.b!=null&&!this.az(b))return null
return this.eE().H(0,b)},
a2(a,b){var s,r,q,p,o=this
t.fH.a(b)
if(o.b==null)return o.c.a2(0,b)
s=o.b5()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.iZ(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.h(A.K(o))}},
b5(){var s=t.g.a(this.c)
if(s==null)s=this.c=A.b(Object.keys(this.a),t.s)
return s},
eE(){var s,r,q,p,o,n=this
if(n.b==null)return n.c
s=A.D(t.N,t.z)
r=n.b5()
for(q=0;p=r.length,q<p;++q){o=r[q]
s.k(0,o,n.h(0,o))}if(p===0)B.a.j(r,"")
else B.a.aG(r)
n.a=n.b=null
return n.c=s},
eq(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.iZ(this.a[a])
return this.b[a]=s}}
A.e1.prototype={
gl(a){return this.a.gl(0)},
I(a,b){var s=this.a
if(s.b==null)s=s.gaj().I(0,b)
else{s=s.b5()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gv(a){var s=this.a
if(s.b==null){s=s.gaj()
s=s.gv(s)}else{s=s.b5()
s=new J.b9(s,s.length,A.l(s).i("b9<1>"))}return s},
q(a,b){return this.a.az(b)}}
A.db.prototype={}
A.dd.prototype={}
A.cf.prototype={
t(a){var s=A.dg(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.dq.prototype={
t(a){return"Cyclic error in JSON stringify"}}
A.fS.prototype={
eT(a,b){var s=A.oc(a,this.geU().a)
return s},
eV(a,b){var s=A.nk(a,this.geW().b,null)
return s},
geW(){return B.bI},
geU(){return B.bH}}
A.fU.prototype={}
A.fT.prototype={}
A.iK.prototype={
dI(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=B.e.ab(a,r,q)
r=q+1
o=A.a8(92)
s.a+=o
o=A.a8(117)
s.a+=o
o=A.a8(100)
s.a+=o
o=p>>>8&15
o=A.a8(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=A.a8(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.a8(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=B.e.ab(a,r,q)
r=q+1
o=A.a8(92)
s.a+=o
switch(p){case 8:o=A.a8(98)
s.a+=o
break
case 9:o=A.a8(116)
s.a+=o
break
case 10:o=A.a8(110)
s.a+=o
break
case 12:o=A.a8(102)
s.a+=o
break
case 13:o=A.a8(114)
s.a+=o
break
default:o=A.a8(117)
s.a+=o
o=A.a8(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=A.a8(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.a8(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=B.e.ab(a,r,q)
r=q+1
o=A.a8(92)
s.a+=o
o=A.a8(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=B.e.ab(a,r,m)},
bH(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.h(new A.dq(a,null))}B.a.j(s,a)},
bA(a){var s,r,q,p,o=this
if(o.dH(a))return
o.bH(a)
try{s=o.b.$1(a)
if(!o.dH(s)){q=A.kR(a,null,o.gcV())
throw A.h(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.jI(p)
q=A.kR(a,r,o.gcV())
throw A.h(q)}},
dH(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=B.j.t(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.dI(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.bH(a)
q.fm(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return!0}else if(t.f.b(a)){q.bH(a)
r=q.fn(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
fm(a){var s,r,q=this.c
q.a+="["
s=J.w(a)
if(s.ga7(a)){this.bA(s.h(a,0))
for(r=1;r<s.gl(a);++r){q.a+=","
this.bA(s.h(a,r))}}q.a+="]"},
fn(a){var s,r,q,p,o,n,m=this,l={}
if(a.gC(a)){m.c.a+="{}"
return!0}s=a.gl(a)*2
r=A.a7(s,null,!1,t.V)
q=l.a=0
l.b=!0
a.a2(0,new A.iL(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.dI(A.v(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.bA(r[n])}p.a+="}"
return!0}}
A.iL.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.a.k(s,r.a++,a)
B.a.k(s,r.a++,b)},
$S:19}
A.iJ.prototype={
gcV(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.bc.prototype={
a9(a,b){if(b==null)return!1
return b instanceof A.bc&&this.a===b.a},
gN(a){return B.c.gN(this.a)},
K(a,b){return B.c.K(this.a,t.fu.a(b).a)},
t(a){var s,r,q,p=this.a,o=p%36e8,n=B.c.O(o,6e7)
o%=6e7
s=n<10?"0":""
r=B.c.O(o,1e6)
q=r<10?"0":""
return""+(p/36e8|0)+":"+s+n+":"+q+r+"."+B.e.fa(B.c.t(o%1e6),6,"0")},
$iav:1}
A.dW.prototype={
t(a){return this.ac()},
$iaq:1}
A.L.prototype={}
A.d4.prototype={
t(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.dg(s)
return"Assertion failed"}}
A.cD.prototype={}
A.aH.prototype={
gbN(){return"Invalid argument"+(!this.a?"(s)":"")},
gbM(){return""},
t(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.x(p),n=s.gbN()+q+o
if(!s.a)return n
return n+s.gbM()+": "+A.dg(s.gc7())},
gc7(){return this.b}}
A.bP.prototype={
gc7(){return A.lr(this.b)},
gbN(){return"RangeError"},
gbM(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.x(q):""
else if(q==null)s=": Not greater than or equal to "+A.x(r)
else if(q>r)s=": Not in inclusive range "+A.x(r)+".."+A.x(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.x(r)
return s}}
A.dh.prototype={
gc7(){return A.d(this.b)},
gbN(){return"RangeError"},
gbM(){if(A.d(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gl(a){return this.f}}
A.cE.prototype={
t(a){return"Unsupported operation: "+this.a}}
A.dR.prototype={
t(a){return"UnimplementedError: "+this.a}}
A.bQ.prototype={
t(a){return"Bad state: "+this.a}}
A.dc.prototype={
t(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.dg(s)+"."}}
A.dE.prototype={
t(a){return"Out of Memory"},
$iL:1}
A.cx.prototype={
t(a){return"Stack Overflow"},
$iL:1}
A.iH.prototype={
t(a){return"Exception: "+this.a}}
A.eZ.prototype={
t(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=B.e.ab(q,0,75)+"..."
return r+"\n"+q}else return r}}
A.e.prototype={
bq(a,b){return A.jS(this,A.r(this).i("e.E"),b)},
cd(a,b){var s=A.r(this)
return new A.n(this,s.i("j(e.E)").a(b),s.i("n<e.E>"))},
q(a,b){var s
for(s=this.gv(this);s.m();)if(J.H(s.gn(),b))return!0
return!1},
ag(a,b){var s,r
A.r(this).i("e.E(e.E,e.E)").a(b)
s=this.gv(this)
if(!s.m())throw A.h(A.Z())
r=s.gn()
while(s.m())r=b.$2(r,s.gn())
return r},
U(a,b,c,d){var s,r
d.a(b)
A.r(this).L(d).i("1(1,e.E)").a(c)
for(s=this.gv(this),r=b;s.m();)r=c.$2(r,s.gn())
return r},
X(a,b){var s
A.r(this).i("j(e.E)").a(b)
for(s=this.gv(this);s.m();)if(!b.$1(s.gn()))return!1
return!0},
aJ(a,b){var s,r,q=this.gv(this)
if(!q.m())return""
s=J.aY(q.gn())
if(!q.m())return s
if(b.length===0){r=s
do r+=J.aY(q.gn())
while(q.m())}else{r=s
do r=r+b+J.aY(q.gn())
while(q.m())}return r.charCodeAt(0)==0?r:r},
G(a,b){var s
A.r(this).i("j(e.E)").a(b)
for(s=this.gv(this);s.m();)if(b.$1(s.gn()))return!0
return!1},
b0(a,b){var s=A.r(this).i("e.E")
if(b)s=A.m(this,s)
else{s=A.m(this,s)
s.$flags=1
s=s}return s},
aR(a){return this.b0(0,!0)},
au(a){return A.dr(this,A.r(this).i("e.E"))},
gl(a){var s,r=this.gv(this)
for(s=0;r.m();)++s
return s},
gC(a){return!this.gv(this).m()},
ga7(a){return!this.gC(this)},
fh(a,b){var s=A.r(this)
return new A.cB(this,s.i("j(e.E)").a(b),s.i("cB<e.E>"))},
aa(a,b){return A.l5(this,b,A.r(this).i("e.E"))},
gp(a){var s=this.gv(this)
if(!s.m())throw A.h(A.Z())
return s.gn()},
gD(a){var s,r=this.gv(this)
if(!r.m())throw A.h(A.Z())
do s=r.gn()
while(r.m())
return s},
I(a,b){var s,r
A.ar(b,"index")
s=this.gv(this)
for(r=b;s.m();){if(r===0)return s.gn();--r}throw A.h(A.fP(b,b-r,this,"index"))},
t(a){return A.mP(this,"(",")")}}
A.b1.prototype={
t(a){return"MapEntry("+A.x(this.a)+": "+A.x(this.b)+")"}}
A.aw.prototype={
gN(a){return A.F.prototype.gN.call(this,0)},
t(a){return"null"}}
A.F.prototype={$iF:1,
a9(a,b){return this===b},
gN(a){return A.cs(this)},
t(a){return"Instance of '"+A.dH(this)+"'"},
gW(a){return A.oD(this)},
toString(){return this.t(this)}}
A.bR.prototype={
gl(a){return this.a.length},
t(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$in9:1}
A.dZ.prototype={
B(a){if(a<=0||a>4294967296)throw A.h(A.l0(u.c+a))
return Math.random()*a>>>0},
$ik2:1}
A.e_.prototype={
dW(){var s=self.crypto
if(s!=null)if(s.getRandomValues!=null)return
throw A.h(A.bs("No source of cryptographically secure random numbers available."))},
af(){var s,r,q=this.a
crypto.getRandomValues(J.jR(B.ah.gc4(q),1,7))
q.$flags&2&&A.a2(q,9)
q.setUint8(0,63)
s=q.getUint8(1)
q.setUint8(1,(s|240)>>>0)
r=q.getFloat64(0,!1)-1
return(s&16)!==0?r+11102230246251565e-32:r},
B(a){var s,r,q,p,o,n,m,l
if(a<=0||a>4294967296)throw A.h(A.l0(u.c+a))
if(a>255)if(a>65535)s=a>16777215?4:3
else s=2
else s=1
r=this.a
r.$flags&2&&A.a2(r,11)
r.setUint32(0,0,!1)
q=4-s
p=A.d(Math.pow(256,s))
for(o=a-1,n=(a&o)>>>0===0;;){crypto.getRandomValues(J.jR(B.ah.gc4(r),q,s))
m=r.getUint32(0,!1)
if(n)return(m&o)>>>0
l=m%a
if(m-l+a<p)return l}},
$ik2:1}
A.jg.prototype={
$2(a,b){return Math.max(A.d(a),J.M(t.b.a(b).b))},
$S:49}
A.j_.prototype={
$2(a,b){var s=this.a
if(!(a>=0&&a<s.length))return A.a(s,a)
return J.z(s[a],b)===0||a*10+b===this.b},
$S:60}
A.jE.prototype={
$2(a,b){return A.d(a)+J.ky(t.L.a(b),new A.jD(this.a)).gl(0)},
$S:52}
A.jD.prototype={
$1(a){return A.d(a)===this.a},
$S:1}
A.jC.prototype={
$1(a){return A.ob(this.a,A.d(a))},
$S:1}
A.jB.prototype={
$1(a){A.d(a)
return a>0&&a<10},
$S:1}
A.jK.prototype={
$1(a){A.d(a)
return a<1||a>6},
$S:1}
A.jL.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.jO.prototype={
$1(a){var s,r
for(s=this.a,r=6;r>=1;--r)if(s[r]>=a)return r*a
return 0},
$S:2}
A.jM.prototype={
$1(a){return B.a.X(t.L.a(a),new A.jN(this.a))},
$S:5}
A.jN.prototype={
$1(a){var s
A.d(a)
s=this.a
if(!(a>=0&&a<7))return A.a(s,a)
return s[a]>0},
$S:1}
A.jQ.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.jP.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.e4.prototype={
dm(a){var s,r,q,p
if(this.a.id){s=this.f
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
p=this.d
if(!(p>=0&&p<r))return A.a(s,p)
p=q===s[p]
s=p}else s=!1
return s},
dC(a,b){var s,r,q,p=this.e,o=p.length
for(s=this.d,r=a,q=0;q<o;++q){r=B.c.u(r+b+o,o)
if(p[r]>=0&&r!==s)return r}return a},
gbu(){var s,r,q,p=A.b([],t.t)
for(s=this.e,r=this.d,q=0;q<s.length;++q)if(q!==r&&s[q]>=0)p.push(q)
return p},
gdz(){var s=this.gbu(),r=A.l(s),q=r.i("n<1>"),p=A.m(new A.n(s,r.i("j(1)").a(new A.iN(this)),q),q.i("e.E")),o=p.length===0?s:p
return B.a.ag(o,new A.iO(this))}}
A.iN.prototype={
$1(a){return!this.a.dm(A.d(a))},
$S:1}
A.iO.prototype={
$2(a,b){var s,r,q
A.d(a)
A.d(b)
s=this.a.e
r=s.length
if(!(b>=0&&b<r))return A.a(s,b)
q=s[b]
if(!(a>=0&&a<r))return A.a(s,a)
return q<s[a]?b:a},
$S:4}
A.ao.prototype={}
A.d7.prototype={
gan(){switch(this.a.a){case 0:var s=20
break
case 1:s=6
break
case 2:s=1
break
case 3:s=0.5
break
default:s=null}return s},
S(a,b,c,d){var s=this.b.B(100),r=[a,b,c,d],q=this.a.a
if(!(q<r.length))return A.a(r,q)
return s<r[q]},
fi(a){var s=a.b,r=s.d*1000
if(s.a.c!==B.f)return Math.min(A.nO(a,this.b),B.j.aM(r*0.5))
return Math.min(650+this.b.B(900)+Math.min(a.gaD().length,10)*55,B.j.aM(r*0.5))},
eQ(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=a.b,b=c.a.c
if(b!==B.f)return A.my(d,a)
if(a.gdB())return A.q(["a","give","c",d.ee(a.d).gJ()],t.N,t.z)
if(a.ay===B.R){s=a.ch
s=s==null?null:s.c
s=s===a.a}else s=!1
if(s)return d.es(a)
if(!a.gaK())return null
r=A.mj(a)
s=c.ch!==B.a4
if(!s||r.length===0)q=0
else{p=A.l(r)
q=new A.n(r,p.i("j(1)").a(new A.eI(a)),p.i("n<1>")).gl(0)/r.length}p=a.gbw()
o=a.d
n=t.t
m=A.b([],n)
for(l=a.c,k=l.length,j=0;j<l.length;l.length===k||(0,A.i)(l),++j){i=l[j]
m.push(i.d===0&&i.e===0?i.c:-1)}n=A.b([],n)
for(k=l.length,j=0;j<l.length;l.length===k||(0,A.i)(l),++j)n.push(l[j].b)
if(b===B.q)b=a.gaK()&&!a.at
else{b=!1
if(a.gaK())if(!a.at)if(s)if(a.e>0||a.f.length!==0)b=c.CW||a.gaD().length===0}h=d.cU(new A.e4(c,p,o,a.a,m,n,a.y,b,a.gdq(),q),a.gaD())
g=B.a.gp(h)
b=d.a
if(b.a>=2&&h.length>1){f=b===B.aq
b=f?6:3
b=A.aE(h,0,A.b7(b,"count",t.S),A.l(h).c).aR(0)
g=d.ei(a,b,r,f?14:3)}e=A.q(["tn",a.cy],t.N,t.z)
b=g.a
s=J.w(b)
if(s.gC(b)){e.k(0,"a",g.d?"draw":"pass")
return e}e.k(0,"a","play")
e.k(0,"c",A.V(b))
p=g.b
if(p>=0)e.k(0,"g",p)
if(c.dx&&o.length-s.gl(b)===1&&d.S(55,85,96,100))e.k(0,"call",!0)
return e},
ee(a){var s,r,q,p,o,n
t.v.a(a)
if(this.a===B.H){s=this.b.B(a.length)
if(!(s>=0&&s<a.length))return A.a(a,s)
return a[s]}s=t.S
r=A.D(s,s)
for(s=a.length,q=0;q<a.length;a.length===s||(0,A.i)(a),++q){p=a[q]
if(p.d==null){o=p.c
n=r.h(0,o)
r.k(0,o,(n==null?0:n)+1)}}return B.a.ag(a,new A.eu(new A.ev(r)))},
es(a){var s,r,q,p=a.ch
p.toString
s=a.d
r=B.a.G(s,new A.ez())
if(a.b.cx&&a.fx===0&&p.a===B.k&&B.a.G(s,new A.eA())&&this.S(35,60,90,95))return A.q(["a","react","k","stack"],t.N,t.z)
if(r){q=B.a.G(a.c,new A.eB())
if(p.a===B.k||s.length<=4||q?this.S(65,92,100,100):this.S(50,70,55,50))return A.q(["a","react","k","shield"],t.N,t.z)}return A.q(["a","react","k","accept"],t.N,t.z)},
cU(a,b){var s,r,q,p,o,n,m,l,k,j=this
t.B.a(b)
s=A.b([],t.dA)
r=A.E(t.N)
for(q=b.length,p=0;p<b.length;b.length===q||(0,A.i)(b),++p){o=b[p]
n=B.a.gp(o).d
if(n!=null&&!r.j(0,n.c))continue
B.a.j(s,j.eA(a,o))}if(a.w){q=a.e
n=a.gdz()
if(!(n>=0&&n<q.length))return A.a(q,n)
m=q[n]<=2?5:0
l=j.a===B.H?3:-6
q=a.y
q=new A.ao(B.b,-1,q*10-(1-q)*8+m+l)
q.d=!0
B.a.j(s,q)}if(a.x){q=j.a.a
if(!(q<4))return A.a(B.az,q)
B.a.j(s,new A.ao(B.b,-1,B.az[q]))}for(q=s.length,n=j.b,p=0;p<s.length;s.length===q||(0,A.i)(s),++p){k=s[p]
k.c=k.c+(n.af()-0.5)*2*j.gan()}B.a.R(s,new A.ex())
return s},
eA(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
t.v.a(a4)
s=J.aa(a4)
r=s.gp(a4)
q=a3.c
p=q.length-s.gl(a4)
o=this.a.a>=2
n=a3.d
m=a3.r
l=a3.dC(n,m)
k=a3.e
if(!(l>=0&&l<k.length))return A.a(k,l)
j=k[l]
i=a3.gdz()
if(!(i>=0&&i<k.length))return A.a(k,i)
h=k[i]
g=!a3.dm(l)
f=r.d
if(f==null){n=s.gl(a4)
m=a3.b
e=m.am(r.c)
m=J.c2(m.b)?0.75:0.45
d=10*n-e*m
m=A.l(q)
n=m.i("j(1)")
m=m.i("n<1>")
c=new A.n(q,n.a(new A.eC(r)),m).gl(0)
if(c>s.gl(a4)){k=o?3:2
d-=k*(c-s.gl(a4))}if(o&&a3.a.z&&s.gl(a4)===1)if(new A.n(q,n.a(new A.eD(r)),m).gl(0)===1)d-=1.5
if(o&&h<=3)d+=e*0.7
return new A.ao(a4,-1,p===0?d+1000:d)}s=a3.b
q=s.b
b=J.w(q)
a=!b.gC(q)&&b.gl(q)===1&&s.am(b.gD(q).c)>=9
a0=-1
switch(f.a){case 0:if(g)if(j<=2)s=15
else s=j<=4?8:4
else s=-12
d=1+s
break
case 3:if(g)s=j<=2?12:3
else s=-10
d=1+s
if(a3.gbu().length===1)d+=4
break
case 2:a1=a3.dC(n,-m)
if(a3.gbu().length===1)d=8
else{if(!(a1>=0&&a1<k.length))return A.a(k,a1)
if(j<k[a1])d=3+(j<=2?9:3)
else d=3}break
case 4:d=1+(a?6:1)
if(p<=4)d+=4
if(p===0)d+=2
break
case 5:d=1-(o?6:2)
if(p<=1)d+=6
break
case 1:d=1+((p-h)*4.5-4)
if(p===0)d-=1500
a0=i
break
case 6:s=a3.gbu()
n=A.l(s)
m=n.i("B<1,c>")
a2=A.m(new A.B(s,n.i("c(1)").a(new A.eE(a3)),m),m.i("P.E"))
d=1+((p-B.a.ag(a2,new A.eF())/a2.length)*4-3)
if(h<=1)d+=10
if(p===0)d-=1300
break
case 7:d=1+(10+(h<=2?8:0))
if(p<=1)d+=10
a0=i
break
default:d=1}if(o&&p<=3&&p>0&&f!==B.a_)d+=4
if(b.gC(q)&&p>3)d-=3
return new A.ao(a4,a0,p===0?d+1000:d)},
ei(a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
t.aJ.a(a3)
t.v.a(a4)
if(B.a.gp(a3).c>500)return B.a.gp(a3)
s=a3.length
r=A.a7(s,0,!1,t.i)
q=this.b
p=new A.d7(B.ap,q)
for(o=a2.a,n=t.z,m=a2.c,l=t.U,k=0;k<a5;++k){j=A.m(a4,l)
B.a.al(j,q)
for(i=0;i<a3.length;++i){h=A.m(j,l)
g=this.eh(a2,h)
f=A.jT(g,q)
if(!(i<a3.length))return A.a(a3,i)
e=a3[i]
if(!(o>=0&&o<m.length))return A.a(m,o)
h=m[o]
d=e.a
if(J.c2(d))d=A.q(["a",e.d?"draw":"pass"],n,n)
else d=A.q(["a","play","c",A.V(d),"g",e.b,"call",!0],n,n)
f.aZ(h.a,d,0)
c=a2.gT().gl(0)*3
h=g.b
b=0
for(;;){if(b<c){d=g.Q
d=d!==B.J&&d!==B.G}else d=!1
if(!d)break
if(!(o<h.length))return A.a(h,o)
d=h[o]
if(!(d.d===0&&d.e===0))break
p.er(f);++b}if(!(i<s))return A.a(r,i)
B.a.k(r,i,r[i]+A.mi(g,o))}}a=new A.ew(r,a5,a3)
for(a0=0,a1=1;s=a3.length,a1<s;++a1){s=a.$1(a1)
q=a.$1(a0)
if(typeof s!=="number")return s.bB()
if(typeof q!=="number")return A.by(q)
if(s>q)a0=a1}if(!(a0>=0&&a0<s))return A.a(a3,a0)
return a3[a0]},
eh(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
t.v.a(b)
s=a.b.eP(0)
r=A.b([],t.c)
for(q=a.c,p=q.length,o=t.Y,n=t.N,m=t.S,l=0;l<q.length;q.length===p||(0,A.i)(q),++l){k=q[l]
j=new A.aQ(k.a,k.b,A.b([],o),A.D(n,m))
j.d=k.d
j.e=k.e
r.push(j)}i=A.jU(s,r)
for(s=i.b,r=a.a,p=a.d,n=t.U,h=0;h<q.length;++h){j=s.length
if(h===r){if(!(h<j))return A.a(s,h)
j=s[h]
g=A.m(p,n)
j.saB(g)}else{f=Math.min(q[h].c,b.length)
if(!(h<j))return A.a(s,h)
j=s[h]
g=A.b([],o)
for(e=0;e<f;++e){if(0>=b.length)return A.a(b,-1)
g.push(b.pop())}j.saB(g)}}i.saA(b)
s=A.m(a.f,n)
i.saH(s)
s=A.b([],t.u)
for(r=a.r,q=r.length,l=0;l<r.length;r.length===q||(0,A.i)(r),++l){p=A.m(r[l],n)
s.push(p)}i.saL(s)
i.r=a.x
i.w=a.y
i.x=a.z
i.sar(A.dr(a.Q,m))
i.saI(A.dr(a.as,m))
i.ax=a.cx
s=i.ay=a.cy
i.cy=s+a.fr
i.db=s+a.fx
i.dy=a.go
s=A.m(a.id,m)
i.sbv(s)
i.CW=1099511627776
i.cx=2199023255552
return i},
er(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=a.a
if(f.Q===B.R){s=f.b
r=f.as.c
if(!(r>=0&&r<s.length))return A.a(s,r)
q=s[r]
s=B.a.G(q.c,new A.ey())?"shield":"accept"
r=t.z
a.aZ(q.a,A.q(["a","react","k",s],r,r),0)
a.cb()
return}s=f.b
r=f.r
if(!(r>=0&&r<s.length))return A.a(s,r)
p=s[r]
o=f.a8()
n=A.bA(o,p.c)
r=p.c
m=f.r
l=t.t
k=A.b([],l)
for(j=s.length,i=0;i<s.length;s.length===j||(0,A.i)(s),++i){h=s[i]
k.push(h.d===0&&h.e===0?h.c.length:-1)}l=A.b([],l)
for(j=s.length,i=0;i<s.length;s.length===j||(0,A.i)(s),++i)l.push(s[i].b)
s=f.w
j=f.e.length!==0||n.length===0
g=B.a.gp(this.cU(new A.e4(f.a,o,r,m,k,l,s,!1,j,0),n))
s=g.a
r=t.z
s=J.c2(s)?A.q(["a","pass"],r,r):A.q(["a","play","c",A.V(s),"g",g.b,"call",!0],r,r)
a.aZ(p.a,s,0)
a.cb()}}
A.eI.prototype={
$1(a){var s
t.U.a(a)
s=this.a.gbw()
return A.c_(new A.cz(s.a,s.b,s.c,s.d,null,-1,0),A.b([a],t.Y))==null},
$S:0}
A.eG.prototype={
$1(a){return t.U.a(a).a},
$S:3}
A.eH.prototype={
$1(a){return!this.a.q(0,t.U.a(a).a)},
$S:0}
A.ev.prototype={
$1(a){var s,r
if(a.d!=null)s=20
else{s=a.c
r=this.a.h(0,s)
r.toString
r=s+(r-1)*4
s=r}return s},
$S:58}
A.eu.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.dJ()
if(typeof r!=="number")return A.by(r)
return s<r?b:a},
$S:10}
A.ez.prototype={
$1(a){return t.U.a(a).d===B.O},
$S:0}
A.eA.prototype={
$1(a){return t.U.a(a).d===B.k},
$S:0}
A.eB.prototype={
$1(a){t.bI.a(a)
return a.d===0&&a.e===0&&a.c<=3},
$S:31}
A.ex.prototype={
$2(a,b){var s=t.g2
s.a(a)
return B.j.K(s.a(b).c,a.c)},
$S:51}
A.eC.prototype={
$1(a){t.U.a(a)
return a.d==null&&a.c===this.a.c},
$S:0}
A.eD.prototype={
$1(a){return t.U.a(a).b==this.a.b},
$S:0}
A.eE.prototype={
$1(a){var s
A.d(a)
s=this.a.e
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a]},
$S:2}
A.eF.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.ew.prototype={
$1(a){var s,r=this.a
if(!(a<r.length))return A.a(r,a)
r=r[a]
s=this.c
if(!(a<s.length))return A.a(s,a)
return r/this.b+s[a].c*0.12},
$S:20}
A.et.prototype={
$1(a){return t.U.a(a).d!=null},
$S:0}
A.ey.prototype={
$1(a){return t.U.a(a).d===B.O},
$S:0}
A.eq.prototype={
$2(a,b){var s=t.b
s.a(a)
return B.c.K(J.M(s.a(b).b),J.M(a.b))},
$S:43}
A.er.prototype={
$1(a){var s,r
A.d(a)
s=this.a
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
if(!(r!==0&&r!==20))if(this.b.q(0,a)){if(!(a<s.length))return A.a(s,a)
s=s[a]===0}else s=!1
else s=!0
return s},
$S:1}
A.es.prototype={
$1(a){var s
A.d(a)
s=this.a
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a]===20},
$S:1}
A.fc.prototype={
$1(a){var s,r,q,p,o,n
t.v.a(a)
s=A.b([],t.Y)
for(r=this.a,q=r.length,p=J.w(a),o=0;o<r.length;r.length===q||(0,A.i)(r),++o){n=r[o]
if(!p.q(a,n))s.push(n)}return s},
$S:21}
A.f9.prototype={
$1(a){var s,r,q,p,o,n,m,l
t.v.a(a)
s=A.a7(4,0,!1,t.S)
for(r=a.length,q=this.a,p=0;p<a.length;a.length===r||(0,A.i)(a),++p){o=a[p]
if(A.fd(q,o)>=0){n=A.fd(q,o)
if(!(n>=0&&n<4))return A.a(s,n)
B.a.k(s,n,s[n]+1)}}m=q.b.B(4)
r=q.a!==B.H
l=0
for(;;){if(!(l<4&&r))break
if(!(l<4))return A.a(s,l)
q=s[l]
if(!(m>=0&&m<4))return A.a(s,m)
if(q>s[m])m=l;++l}return m},
$S:59}
A.fa.prototype={
$1(a){t.U.a(a)
return a.e!=null&&a.b==null},
$S:0}
A.fb.prototype={
$1(a){var s=this.a
return A.fd(s,t.U.a(a))===A.fd(s,this.b)},
$S:0}
A.f_.prototype={
$1(a){return J.z(t.L.a(a),0)===this.a.a},
$S:5}
A.f2.prototype={
$1(a){var s=this.a.d,r=A.l(s)
return new A.n(s,r.i("j(1)").a(new A.f3(a)),r.i("n<1>")).gl(0)},
$S:3}
A.f3.prototype={
$1(a){return t.U.a(a).c===this.a.c},
$S:0}
A.f1.prototype={
$1(a){var s,r=a.c
if(r===2)r=15
s=this.a.$1(a)
if(typeof s!=="number")return s.b1()
return r+(s-1)*3},
$S:3}
A.f0.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return J.aG(s.$1(a),s.$1(b))},
$S:6}
A.fg.prototype={
$1(a){var s=this.a.d,r=A.l(s)
return new A.n(s,r.i("j(1)").a(new A.fh(a)),r.i("n<1>")).gl(0)},
$S:2}
A.fh.prototype={
$1(a){return t.U.a(a).c===this.a},
$S:0}
A.fe.prototype={
$1(a){return!J.d1(this.a,t.U.a(a))},
$S:0}
A.ff.prototype={
$1(a){return t.U.a(a).c===2},
$S:0}
A.f5.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=B.c.K(s.h(0,b).length,s.h(0,a).length)
return r!==0?r:B.c.K(a,b)},
$S:4}
A.f6.prototype={
$1(a){return!B.a.q(this.a,t.U.a(a))},
$S:0}
A.f7.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.f8.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return B.c.K(s.h(0,a.c).length,s.h(0,b.c).length)},
$S:6}
A.f4.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i=this.b,h=i.R8,g=h.length,f=this.a,e=i.a,d=a>=0
i=i.c
s=i.length
r=0
q=0
for(;;){if(!(q<f&&d))break
A:{if(q!==e){if(!(q<s))return A.a(i,q)
p=i[q]
p=!(p.d===0&&p.e===0)}else p=!0
if(p)break A
if(!(q<g))return A.a(h,q)
p=h[q]
o=p.length
n=q*2
m=0
for(;m<o;++m){l=p[m]
if(l<1||l>56)k=-1
else k=B.c.u((f===2?n:q)*14+l-1,56)
if(k<0)continue
j=B.c.u(a-k+56,56)
if(j>=1&&j<=6&&l+j<=56)++r}}++q}return r},
$S:2}
A.hz.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.dJ()
if(typeof r!=="number")return A.by(r)
return s<r?b:a},
$S:10}
A.hy.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.bB()
if(typeof r!=="number")return A.by(r)
return s>r?b:a},
$S:10}
A.h8.prototype={
$1(a){return J.au(t.v.a(a))},
$S:23}
A.he.prototype={
$1(a){var s=this.a
return A.ke(a,s)*10+A.e7(a,s)},
$S:3}
A.h9.prototype={
$1(a){t.U.a(a)
return a.c===14&&a.f.a!==this.a},
$S:0}
A.ha.prototype={
$1(a){return t.U.a(a).f.a!==this.a},
$S:0}
A.hb.prototype={
$1(a){return t.U.a(a).f.a!==this.a},
$S:0}
A.hc.prototype={
$1(a){var s=this.a
return A.ke(a,s)*10-A.e7(a,s)},
$S:3}
A.hd.prototype={
$1(a){var s=this.a,r=A.e7(a,s)
return r+(a.f.a===s?200:0)},
$S:3}
A.h7.prototype={
$1(a){var s,r,q,p,o=A.m(this.a.d,t.U),n=this.b
if(n!=null)o.push(n)
for(n=o.length,s=0,r=0;r<n;++r){q=o[r]
if(q.f.a===a){switch(q.c){case 11:p=3.5
break
case 9:p=2.5
break
case 14:p=1.5
break
case 10:p=1.2
break
default:p=0.7
break}s+=p}else if(q.c===14)++s}return s+A.kL(this.c)*0.15},
$S:20}
A.hE.prototype={
$1(a){return A.k1(this.a,a)},
$S:3}
A.hf.prototype={
$2(a,b){var s,r=t.U
r.a(a)
s=this.a
return B.c.K(A.k1(s,r.a(b)),A.k1(s,a))},
$S:6}
A.hg.prototype={
$1(a){return J.au(t.v.a(a))},
$S:23}
A.hh.prototype={
$1(a){t.U.a(a)
return!(a.f===B.N&&a.c>=12)},
$S:0}
A.hj.prototype={
$1(a){return t.U.a(a).f==this.a},
$S:0}
A.hk.prototype={
$1(a){return t.U.a(a).c},
$S:3}
A.hi.prototype={
$1(a){return t.U.a(a).c<this.a},
$S:0}
A.hl.prototype={
$1(a){return a.c},
$S:3}
A.hm.prototype={
$1(a){return A.e8(t.U.a(a))===0},
$S:0}
A.hn.prototype={
$1(a){t.U.a(a)
return!(a.f===B.N&&a.c===12)},
$S:0}
A.ho.prototype={
$1(a){return a.c},
$S:3}
A.hp.prototype={
$1(a){return a.c},
$S:3}
A.hA.prototype={
$1(a){return J.d1(t.v.a(a),this.a)},
$S:7}
A.hB.prototype={
$2(a,b){var s
A.d(a)
t.v.a(b)
s=A.bZ(b)
return a+A.jx(s==null?b:s)},
$S:24}
A.hC.prototype={
$1(a){var s
t.U.a(a)
if(a.a!==this.a)s=!(a.f!=null&&a.c===0)
else s=!1
return s},
$S:0}
A.hD.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j
for(s=this.a,r=s.length,q=a.f,p=a.c,o=a.a,n=0,m=0;m<r;++m){l=s[m]
if(l.a!==o)k=l.f!=null&&l.c===0
else k=!0
if(k)continue
k=l.c
if(k===p&&l.f!=q)n+=6
j=l.f==q
if(j&&Math.abs(k-p)===1)n+=6
if(j&&Math.abs(k-p)===2)n+=3}s=q!=null&&p===0?25:A.ec(p)
return n*10-s+B.j.aM(A.kL(this.b)*4)},
$S:3}
A.hq.prototype={
$1(a){t.U.a(a)
return!(a.f!=null&&a.c===0)},
$S:0}
A.hr.prototype={
$0(){return this.a},
$S:18}
A.hs.prototype={
$0(){return this.a},
$S:18}
A.ht.prototype={
$1(a){return A.bZ(t.v.a(a))==null},
$S:7}
A.hu.prototype={
$2(a,b){var s,r=t.v
r.a(a)
r=A.bZ(r.a(b))
r.toString
r=A.jx(r)
s=A.bZ(a)
s.toString
return B.c.K(r,A.jx(s))},
$S:30}
A.hv.prototype={
$1(a){return this.a.q(0,t.U.a(a).a)},
$S:0}
A.hw.prototype={
$1(a){return t.U.a(a).a},
$S:3}
A.af.prototype={
ac(){return"Suit."+this.b}}
A.a3.prototype={
ac(){return"Power."+this.b}}
A.b4.prototype={
ac(){return"Special."+this.b}}
A.an.prototype={
ac(){return"Pip."+this.b}}
A.o.prototype={
gbz(){var s=this,r=s.e!=null
if(r&&s.b==null)r=50
else if(r)r=20
else r=s.d!=null?15:s.c
return r},
gJ(){var s,r,q=this,p=q.d
if(p!=null)return p.c+"."+q.a
p=q.f
if(p!=null)return p.c+q.c+"."+q.a
p=q.e
if(p!=null){s=q.b
s=s==null?null:s.c
if(s==null)s="n"
p=p.c
r=q.c
return s+p+A.x(r===0?"":r)+"."+q.a}return q.b.c+q.c+"."+q.a},
a9(a,b){var s=this
if(b==null)return!1
return b instanceof A.o&&b.a===s.a&&b.b==s.b&&b.c===s.c&&b.d==s.d&&b.e==s.e&&b.f==s.f},
gN(a){var s=this
return A.hG(s.a,s.b,s.c,s.d,s.e,s.f)},
t(a){return this.gJ()}}
A.fi.prototype={
$1(a){var s
t._.a(a)
s=this.a
if(0>=s.length)return A.a(s,0)
return a.c===s[0]},
$S:28}
A.I.prototype={
ac(){return"GameMode."+this.b}}
A.U.prototype={
ac(){return"Game."+this.b}}
A.Y.prototype={
ac(){return"HouseRule."+this.b}}
A.aZ.prototype={
ac(){return"DrawRule."+this.b}}
A.aI.prototype={
ac(){return"BotLevel."+this.b}}
A.a6.prototype={
ac(){return"ChaosEvent."+this.b}}
A.ia.prototype={
gca(){var s,r=this.a.c
A:{s=4
if(B.C===r||B.D===r||B.p===r){s=3
break A}if(B.A===r)break A
if(!this.id)s=this.go?3:2
break A}return s},
gf8(){var s,r=this.a.c
A:{s=6
if(B.B===r||B.u===r||B.v===r||B.w===r||B.n===r){s=2
break A}if(B.x===r)break A
if(B.o===r||B.z===r||B.A===r||B.p===r){s=4
break A}if(B.q===r)break A
s=8
break A}return s},
geS(){return this.a.c===B.y&&this.b>4?2:1},
geR(){var s,r=this,q=r.a.c
A:{if(B.m===q){s=113
break A}if(B.z===q||B.B===q||B.u===q||B.v===q||B.w===q||B.n===q||B.x===q){s=0
break A}if(B.A===q){s=32
break A}if(B.p===q){s=r.b===3?51:52
break A}if(B.q===q){s=108
break A}if(B.f===q){s=r.ge2()
break A}s=52*r.geS()
break A}return s},
ge2(){var s=this,r=s.y
return s.r*s.w.length*s.x.length+new A.am(r,A.r(r).i("am<2>")).U(0,0,new A.ig(),t.S)},
cc(){var s,r,q=this,p="turnSeconds",o="maxRoundSeconds",n="handSize",m="lastCardPenalty",l="lastCardWindow",k=A.b([],t.s),j=q.b
if(j<2||j>8)B.a.j(k,"seats")
s=q.a
r=s.c
if(r!==B.f){if(j<q.gca()||j>q.gf8())B.a.j(k,"seats")
j=q.d
if(j<5||j>120)B.a.j(k,p)
j=q.f
if(j<1||j>15)B.a.j(k,"rounds")
j=q.k3
if(j<120||j>3600)B.a.j(k,o)
if(r===B.z){j=q.c
j=j<1||j>4}else{j=q.c
j=j<3||j>10}if(j)B.a.j(k,n)
j=q.dy
if(j<1||j>5)B.a.j(k,m)
j=q.fr
if(j<1000||j>1e4)B.a.j(k,l)
if(q.id||q.go)B.a.j(k,"flags")
if(!B.c0.h(0,r).eO(q.p2))B.a.j(k,"house")
return k}if(s===B.a5&&j!==2)B.a.j(k,"duelSeats")
if(q.id)s=j<4||(j&1)===1
else s=!1
if(s)B.a.j(k,"teamSeats")
if(q.go&&j<3)B.a.j(k,"survivalSeats")
s=q.c
if(s<3||s>15)B.a.j(k,n)
r=q.d
if(r<5||r>120)B.a.j(k,p)
r=q.e
if(r<2||r>15)B.a.j(k,"reactionSeconds")
r=q.f
if(r<1||r>15)B.a.j(k,"rounds")
r=q.r
if(r<1||r>3)B.a.j(k,"copies")
r=q.w
if(r.length===0||A.aB(r,A.l(r).c).a!==r.length)B.a.j(k,"suits")
r=q.x
if(r.length<4||A.aB(r,A.l(r).c).a!==r.length||B.a.G(r,new A.im()))B.a.j(k,"values")
r=q.y
if(new A.am(r,A.r(r).i("am<2>")).G(0,new A.io()))B.a.j(k,"powers")
if(!q.z&&!q.Q&&!q.as)B.a.j(k,"matching")
r=q.at
if(r<1||r>4)B.a.j(k,"maxCombo")
r=q.cy
if(r<1||r>6)B.a.j(k,"attackCount")
r=q.db
if(r<1||r>3)B.a.j(k,"stealCount")
r=q.dy
if(r<1||r>5)B.a.j(k,m)
r=q.fr
if(r<1000||r>1e4)B.a.j(k,l)
r=q.k2
if(r<0||r>30)B.a.j(k,"eventPercent")
r=q.k3
if(r<120||r>3600)B.a.j(k,o)
if(j*s+j>q.geR())B.a.j(k,"deckTooSmall")
return k},
ds(a,b){var s=this,r=b==null?s.b:b,q=a==null?s.k2:a
return A.l4(s.k4,s.cy,s.ok,s.r,s.CW,s.ch,q,s.k1,s.c,s.fx,s.fy,s.p2,s.dy,s.dx,s.fr,s.z,s.as,s.Q,s.at,s.k3,s.a,s.ay,s.y,s.ax,s.e,s.f,r,s.p1,s.cx,s.db,s.w,s.go,s.id,s.d,s.x)},
eP(a){return this.ds(a,null)},
dr(a){return this.ds(null,a)},
a3(){var s,r,q=this,p=A.D(t.N,t.z)
p.k(0,"mode",q.a.b)
p.k(0,"seats",q.b)
p.k(0,"hand",q.c)
p.k(0,"turn",q.d)
p.k(0,"react",q.e)
p.k(0,"rounds",q.f)
p.k(0,"copies",q.r)
s=q.w
r=A.l(s)
p.k(0,"suits",new A.B(s,r.i("p(1)").a(new A.ih()),r.i("B<1,p>")).dw(0))
p.k(0,"values",B.a.aJ(q.x,","))
p.k(0,"powers",new A.B(B.Q,t.gz.a(new A.ii(q)),t.d_).aJ(0,","))
p.k(0,"flags",new A.B(A.b([q.z,q.Q,q.as,q.ax,q.ay,q.CW,q.cx,q.dx,q.fx,q.fy,q.go,q.id,q.k4,q.p1],t.e),t.g9.a(new A.ij()),t.eJ).dw(0))
p.k(0,"combo",q.at)
p.k(0,"draw",q.ch.b)
p.k(0,"atk",q.cy)
p.k(0,"steal",q.db)
p.k(0,"pen",q.dy)
p.k(0,"win",q.fr)
r=q.k1
s=A.r(r)
p.k(0,"events",new A.bd(r,s.i("p(1)").a(new A.ik()),s.i("bd<1,p>")).aJ(0,","))
p.k(0,"evp",q.k2)
p.k(0,"max",q.k3)
p.k(0,"bot",q.ok.b)
s=q.p2
if(s.a!==0){r=A.r(s)
p.k(0,"house",new A.bd(s,r.i("p(1)").a(new A.il()),r.i("bd<1,p>")).aJ(0,","))}return p}}
A.ig.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.im.prototype={
$1(a){A.d(a)
return a<1||a>12},
$S:1}
A.io.prototype={
$1(a){A.d(a)
return a<0||a>8},
$S:1}
A.ih.prototype={
$1(a){return t._.a(a).c},
$S:39}
A.ii.prototype={
$1(a){var s=this.a.y.h(0,t.a.a(a))
return s==null?0:s},
$S:34}
A.ij.prototype={
$1(a){return A.a1(a)?"1":"0"},
$S:35}
A.ik.prototype={
$1(a){return t.h.a(a).b},
$S:36}
A.il.prototype={
$1(a){return t.W.a(a).b},
$S:37}
A.ib.prototype={
$1(a){return A.v(a)==="1"},
$S:12}
A.ic.prototype={
$1(a){return t._.a(a).c===this.a},
$S:28}
A.id.prototype={
$1(a){return A.v(a).length!==0},
$S:12}
A.ie.prototype={
$1(a){return A.v(a).length!==0},
$S:12}
A.O.prototype={
cb(){var s=this.c,r=A.m(s,t.fp)
B.a.aG(s)
return r},
ci(a){var s,r,q,p,o,n,m,l=this.a,k=t.S,j=A.m(l.fx,k);++l.ax
s=l.a
r=A.j9(s)
B.a.al(r,this.b)
l.saA(r)
r=t.Y
l.saH(A.b([],r))
q=t.u
l.saL(A.b([],q))
l.f=null
l.w=1
l.x=-1
l.sar(A.E(k))
l.saI(A.E(k))
l.as=null
p=t.p
l.sc6(A.b([],p))
l.dx=l.db=l.cy=0
l.dy=!1
l.fr=0
o=t.t
l.sbv(A.b([],o))
l.sdu(A.b([],o))
l.go=-1
l.k2=l.k1=l.id=0
l.sdt(A.b([],o))
l.sbe(A.b([],q))
l.sbd(A.E(k))
l.sbg(A.E(k))
l.saC(A.b([],p))
l.p3=0
l.saS(A.b([],o))
l.sbr(A.b([],o))
l.sdv(A.D(t.N,k))
l.cx=a+s.k3*1000
for(k=l.b,s=k.length,n=0;n<k.length;k.length===s||(0,A.i)(k),++n){m=k[n]
m.saB(A.b([],r))
m.d=0
m.x=!1
m.z=m.y=0}this.a1(j,a);++l.ch},
a1(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.L.a(a)
s=h.a
r=s.gT()
q=A.m(r,r.$ti.i("e.E"))
for(r=s.a,p=r.c,o=s.b,n=0;n<p;++n)for(m=q.length,l=0;l<q.length;q.length===m||(0,A.i)(q),++l){k=q[l]
if(!(k>=0&&k<o.length))return A.a(o,k)
j=o[k].c
i=s.c
if(0>=i.length)return A.a(i,-1)
B.a.j(j,i.pop())}B.a.j(h.c,new A.f("deal",-1,-1,p,B.b,null,B.b,B.d))
p=h.b.B(q.length)
o=q.length
if(!(p>=0&&p<o))return A.a(q,p)
s.r=q[p]
if(r.fx){r=a.length
r=r===o&&r>1}else r=!1
if(r){h.dj(B.a.gp(a),B.a.gD(a))
r=a.length
if(r>=6)h.dj(a[1],a[r-2])}if(s.at.length!==0){s.Q=B.F
s.CW=b+15e3}else h.F(s.r,b)},
dj(a,b){var s,r,q,p,o,n,m,l,k=this.a,j=k.b
if(!(b>=0&&b<j.length))return A.a(j,b)
for(s=j[b].c,r=s.length,q=!k.a.fy,p=null,o=0;o<r;++o){n=s[o]
m=n.d!=null
if(m&&q)continue
if(p!=null){l=n.e!=null
if(l&&n.b==null)m=50
else if(l)m=20
else m=m?15:n.c
l=p.e!=null
if(l&&p.b==null)l=50
else if(l)l=20
else l=p.d!=null?15:p.c
l=m>l
m=l}else m=!0
if(m)p=n}if(p==null){B.a.j(this.c,new A.f("tributeNone",b,a,0,B.b,null,B.b,B.d))
return}B.a.H(s,p)
if(!(a>=0&&a<j.length))return A.a(j,a)
B.a.j(j[a].c,p)
B.a.j(k.at,A.b([a,b],t.t))
B.a.j(this.c,new A.f("tribute",b,a,1,B.b,null,A.b([p],t.Y),A.ae([b,a],t.S)))},
M(a){var s,r,q,p,o=this.a,n=o.b,m=n.length
for(s=o.a.ay,r=a,q=0;q<m;++q){r=B.c.u(r+o.w+m,m)
if(!(r<n.length))return A.a(n,r)
p=n[r]
if(!(p.d===0&&p.e===0))continue
if(s&&o.y.q(0,r))continue
return r}return a},
F(a,b){var s,r,q,p,o=this.a
for(s=o.b,r=s.length,q=0;q<r;++q)s[q].x=!1;++o.ay
o.r=a
o.saI(A.E(t.S))
o.as=null
o.Q=B.h
B.a.j(this.c,new A.f("turn",a,-1,0,B.b,null,B.b,B.d))
this.ej()
p=o.a.d
o.CW=b+(o.ay<o.dx?Math.max(4,B.c.O(p,2)):p)*1000},
bI(){var s,r,q,p,o=this.a
for(s=o.e,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q){p=s[q]
B.a.E(o.d,p)}o.saL(A.b([],t.u))
o.sar(A.E(t.S))},
bF(a){var s,r,q,p,o,n,m=this,l=m.a
if(l.e.length!==0){s=l.gT()
r=s.$ti
q=r.i("j(e.E)").a(new A.fk(l))
p=l.y
p=new A.n(s,q,r.i("n<e.E>")).X(0,p.gae(p))
s=p}else s=!1
if(s){o=l.x
m.bI()
s=l.b
if(!(o>=0&&o<s.length))return A.a(s,o)
s=s[o]
n=s.d===0&&s.e===0?o:m.M(o)
B.a.j(m.c,new A.f("pileWon",o,n,0,B.b,null,B.b,B.d))
m.F(n,a)
return}if(l.e.length===0){s=l.gT()
r=l.y
r=s.X(0,r.gae(r))
s=r}else s=!1
if(s){l.db=0
l.sar(A.E(t.S))}m.F(m.M(l.r),a)},
cA(a,b,c){var s,r,q,p,o=this.a,n=t.Y,m=A.b([],n)
for(s=this.b,r=this.c,q=0;q<b;++q){if(o.c.length===0){p=o.d
if(p.length===0)break
B.a.al(p,s)
o.saA(p)
o.saH(A.b([],n))
B.a.j(r,new A.f("reshuffle",-1,-1,o.c.length,B.b,null,B.b,B.d))}p=o.c
if(0>=p.length)return A.a(p,-1)
B.a.j(m,p.pop())}if(m.length===0)return 0
n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
n=n[a]
B.a.E(n.c,m)
n.y=0
n.aF("drawn",m.length)
n=m.length
s=c?"penalty":null
B.a.j(r,new A.f("draw",a,-1,n,B.b,s,m,A.ae([a],t.S)))
return m.length},
aU(a,b){return this.cA(a,b,!1)},
aZ(a,b,c){var s,r=this.a,q=r.V(0,a)
if(q<0)return"unknownPlayer"
s=this.a4(q,b,c)
if(s==null)++r.ch
return s},
gbp(){var s,r,q,p=this.a
switch(p.Q.a){case 1:p=A.ae([p.r],t.S)
break
case 2:p=A.ae([p.as.c],t.S)
break
case 0:s=A.E(t.S)
for(p=p.at,r=p.length,q=0;q<p.length;p.length===r||(0,A.i)(p),++q)s.j(0,J.z(p[q],0))
p=s
break
default:p=B.d
break}return p},
a4(a,b,c){var s,r=this
switch(b.h(0,"a")){case"play":s=r.aw(a,b,c)
break
case"draw":s=r.aE(a,b,c)
break
case"pass":s=r.ao(a,b,c)
break
case"react":s=r.ea(a,b,c)
break
case"call":s=r.bG(a,c)
break
case"report":s=r.ew(a,b,c)
break
case"give":s=r.bS(a,b,c)
break
default:s="unknownAction"
break}return s},
P(a,b){var s=this.a
if(s.Q!==B.h)return"wrongPhase"
if(s.r!==a)return"notYourTurn"
if(b.h(0,"tn")!=null&&!J.H(b.h(0,"tn"),s.ay))return"stale"
return null},
aw(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=e.P(a,b)
if(d!=null)return d
s=e.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=b.h(0,"c")
if(t.j.b(p)){o=J.w(p)
o=o.gC(p)||o.gl(p)>4}else o=!0
if(o)return"empty"
n=A.b([],t.Y)
for(o=J.C(p);o.m();){m=o.gn()
l=B.a.Y(q.c,new A.fs(m))
if(l<0)return"notInHand"
k=q.c
if(!(l<k.length))return A.a(k,l)
B.a.j(n,k[l])}j=A.c_(s.a8(),n)
if(j!=null)return j
i=B.a.gp(n).d
o=i==null
if(!o)k=i===B.a_||i===B.a0
else k=!1
if(k){h=b.h(0,"g")
k=!0
if(A.a9(h))if(!(h<0)){g=r.length
if(!(h>=g))if(h!==a){if(h>>>0!==h||h>=g)return A.a(r,h)
r=r[h]
r=!(r.d===0&&r.e===0)}else r=k
else r=k}else r=k
else r=k
if(r)return"badTarget"
f=h}else f=-1
if(J.H(b.h(0,"call"),!0)&&q.c.length-n.length===1)e.bG(a,c)
B.a.ak(q.c,B.a.gae(n))
q.Q=0
q.aF("played",n.length)
if(n.length>1)q.A("combos")
if(n.length===4)q.A("quads")
B.a.j(e.c,new A.f("play",a,f,n.length,n,null,B.b,B.d))
if(o){if(!s.a.ay)s.sar(A.E(t.S))
B.a.j(s.e,n)
s.f=null
s.x=a
e.aN(a,c)
e.ba(a)
if(s.Q===B.h)e.bF(c)
return null}e.bI()
B.a.j(s.d,B.a.gp(n))
s.f=B.a.gp(n)
s.x=a
q.A("powers")
e.ep(a,i,f,c)
return null},
ep(a,b,c,d){var s,r,q,p,o,n,m,l,k=this,j=null,i=k.a,h=i.b,g=h.length
if(!(a>=0&&a<g))return A.a(h,a)
s=h[a]
if(i.dy)r=b===B.k||b===B.Z||b===B.a0
else r=!1
if(r){i.dy=!1
q=2}else q=1
switch(b.a){case 0:s.A("attacks")
k.c3(new A.bO(B.k,a,k.M(a),i.a.cy*q),d)
break
case 3:s.A("blocks")
k.c3(new A.bO(B.Z,a,k.M(a),q),d)
break
case 2:h=i.gT().gl(0)
g=-i.w
i.w=g
B.a.j(k.c,new A.f("reverse",a,-1,g,B.b,j,B.b,B.d))
k.aT(a,h===2,d)
break
case 4:B.a.j(k.c,new A.f("domination",a,-1,0,B.b,j,B.b,B.d))
k.aT(a,!0,d)
break
case 5:k.aT(a,!1,d)
break
case 1:if(!(c>=0&&c<g))return A.a(h,c)
p=h[c]
o=s.c
s.saB(p.c)
p.saB(o)
p.y=0
s.A("swaps")
B.a.j(k.c,new A.f("swap",a,c,0,B.b,j,B.b,B.d))
k.aT(a,!1,d)
break
case 6:k.d2(a)
s.A("chaos")
k.aT(a,!1,d)
break
case 7:n=Math.min(i.a.db*q,s.c.length)
m=A.b([],t.Y)
for(g=k.b,l=0;l<n;++l){r=s.c
B.a.j(m,B.a.Z(r,g.B(r.length)))}if(!(c>=0&&c<h.length))return A.a(h,c)
B.a.E(h[c].c,m)
if(n>0){if(!(c<h.length))return A.a(h,c)
h[c].y=0}s.A("steals")
B.a.j(k.c,new A.f("steal",a,c,n,B.b,j,m,A.ae([a,c],t.S)))
k.aT(a,!1,d)
break}},
d2(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.aQ(a),g=t.Y,f=A.b([],g)
for(s=h.length,r=i.a.b,q=0;q<h.length;h.length===s||(0,A.i)(h),++q){p=h[q]
if(!(p>=0&&p<r.length))return A.a(r,p)
B.a.E(f,r[p].c)}s=i.b
B.a.al(f,s)
o=f.length
n=h.length
m=B.c.bC(o,n)
for(q=0;q<h.length;h.length===n||(0,A.i)(h),++q){p=h[q]
if(!(p>=0&&p<r.length))return A.a(r,p)
o=r[p]
l=A.b([],g)
for(k=0;k<m;++k){if(0>=f.length)return A.a(f,-1)
l.push(f.pop())}o.saB(l)
o.y=0}j=A.m(h,t.S)
B.a.al(j,s)
for(k=0;g=f.length,g!==0;++k){if(!(k<j.length))return A.a(j,k)
s=j[k]
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s].c
if(0>=g)return A.a(f,-1)
B.a.j(s,f.pop())}B.a.j(i.c,new A.f("chaos",a,-1,0,B.b,null,B.b,B.d))},
aT(a,b,c){var s,r=this,q=r.a
r.aN(a,c)
r.ba(a)
if(q.Q!==B.h)return
if(b){s=q.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=s.d===0&&s.e===0}else s=!1
r.F(s?a:r.M(a),c)},
cs(a){var s=this.a,r=!1
if(s.a.cx)if(s.ay>=s.db){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=B.a.G(s[a].c,new A.fl())}else s=r
else s=r
return s},
c3(a,b){var s,r,q,p=this,o=p.a
o.as=a
s=a.a===B.k
r=s?"attack":"block"
q=a.c
B.a.j(p.c,new A.f(r,a.b,q,a.d,B.b,null,B.b,B.d))
r=o.b
if(!(q>=0&&q<r.length))return A.a(r,q)
if(!B.a.G(r[q].c,new A.fv()))s=s&&p.cs(q)
else s=!0
if(s){o.Q=B.R
o.CW=b+o.a.e*1000}else p.bT(b)},
bT(a){var s,r,q,p,o=this,n=o.a,m=n.as
m.toString
n.Q=B.h
n.as=null
s=m.c
r=m.b
q=o.c
if(m.a===B.k){m=m.d
o.aU(s,m)
B.a.j(q,new A.f("attackHit",r,s,m,B.b,null,B.b,B.d))}else{B.a.j(q,new A.f("blocked",r,s,0,B.b,null,B.b,B.d))
for(m=m.d,p=1;p<m;++p)s=o.M(s)}o.aN(r,a)
o.ba(r)
if(n.Q!==B.h)return
o.F(o.M(s),a)},
ea(a,b,c){var s,r,q,p,o=this,n=null,m=o.a,l=m.as
if(m.Q!==B.R||l==null)return"wrongPhase"
if(l.c!==a)return"notYourTurn"
s=m.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
switch(b.h(0,"k")){case"accept":o.bT(c)
return n
case"shield":q=B.a.Y(r.c,new A.ft())
if(q<0)return"noShield"
p=B.a.Z(r.c,q)
B.a.j(m.d,p)
m.f=p
m.Q=B.h
m.as=null
r.A("played")
r.A("shields")
s=l.b
B.a.j(o.c,new A.f("shield",a,s,0,A.b([p],t.Y),n,B.b,B.d))
o.aN(s,c)
o.aN(a,c)
o.ba(s)
if(m.Q!==B.h)return n
o.F(r.d===0&&r.e===0?a:o.M(a),c)
return n
case"stack":if(l.a!==B.k||!o.cs(a))return"cannotStack"
s=r.c
p=B.a.Z(s,B.a.Y(s,new A.fu()))
B.a.j(m.d,p)
m.f=p
m.Q=B.h
r.A("played")
r.A("attacks")
B.a.j(o.c,new A.f("play",a,-1,1,A.b([p],t.Y),n,B.b,B.d))
s=l.b
o.aN(s,c)
o.ba(s)
if(m.Q!==B.h)return n
o.c3(new A.bO(B.k,a,o.M(a),l.d+m.a.cy),c)
return n}return"unknownAction"},
aE(a,b,c){var s,r,q,p,o,n,m=this,l=m.P(a,b)
if(l!=null)return l
s=m.a
r=s.a
q=s.b
if(!(a>=0&&a<q.length))return A.a(q,a)
p=q[a]
q=r.ch
if(q===B.a4)return"drawDisabled"
if(s.z.a!==0)return"alreadyDrew"
if(!r.CW&&A.bA(s.a8(),p.c).length!==0)return"canPlay"
if(s.c.length===0&&s.d.length===0)return"noCards"
p.Q=0
o=q===B.ay?5:1
for(n=0;n<o;++n){if(m.aU(a,1)===0)break
s.z.j(0,B.a.gD(p.c).a)
if(A.bA(s.a8(),p.c).length!==0)return null}s.y.j(0,a)
B.a.j(m.c,new A.f("pass",a,-1,0,B.b,"drew",B.b,B.d))
m.bF(c)
return null},
ao(a,b,c){var s,r,q,p=this,o=p.P(a,b)
if(o!=null)return o
s=p.a
r=!1
if(s.e.length===0)if(s.z.a===0){r=s.a8()
q=s.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q=A.bA(r,q[a].c).length!==0
r=q}if(r)return"mustLead"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
s.y.j(0,a)
B.a.j(p.c,new A.f("pass",a,-1,0,B.b,null,B.b,B.d))
p.bF(c)
return null},
aN(a,b){var s,r,q=this.a,p=q.b
if(!(a>=0&&a<p.length))return A.a(p,a)
s=p[a]
p=q.a
if(p.dx)r=!(s.d===0&&s.e===0)||s.c.length!==1||s.x
else r=!0
if(r)return
s.y=b+p.fr
B.a.j(this.c,new A.f("lastCard",a,-1,0,B.b,null,B.b,B.d))},
bG(a,b){var s,r=this.a,q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
s=q[a]
if(!r.a.dx)return"ruleDisabled"
if(!(s.d===0&&s.e===0))return"notActive"
if(s.y>b)s.y=0
else{q=!1
if(r.Q===B.h)if(r.r===a){q=s.c.length
q=q>=2&&q<=5&&!s.x}if(q)s.x=!0
else return"cannotCall"}B.a.j(this.c,new A.f("called",a,-1,0,B.b,null,B.b,B.d))
return null},
ew(a,b,c){var s,r,q,p,o=this.a,n=b.h(0,"g"),m=o.a
if(!m.dx)return"ruleDisabled"
if(!A.a9(n)||n<0||n>=o.b.length||n===a)return"badTarget"
s=o.b
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
p=q.z
if(p>=3)return"reportsBlocked"
if(n>>>0!==n||n>=r)return A.a(s,n)
s=s[n]
if(s.y>c)r=!(s.d===0&&s.e===0)
else r=!0
if(r){q.z=p+1
return"noWindow"}s.y=0
q.A("reports")
m=m.dy
B.a.j(this.c,new A.f("reported",a,n,m,B.b,null,B.b,B.d))
this.cA(n,m,!0)
return null},
bS(a,b,c){var s,r,q,p=this.a
if(p.Q!==B.F)return"wrongPhase"
s=B.a.Y(p.at,new A.fq(a))
if(s<0)return"notYourTurn"
r=p.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=B.a.Y(r[a].c,new A.fr(b))
if(q<0)return"notInHand"
this.cE(s,q,c)
return null},
cE(a,b,c){var s,r=this.a,q=B.a.Z(r.at,a),p=r.b,o=J.w(q),n=o.h(q,0)
if(!(n>=0&&n<p.length))return A.a(p,n)
s=B.a.Z(p[n].c,b)
n=o.h(q,1)
if(!(n>=0&&n<p.length))return A.a(p,n)
B.a.j(p[n].c,s)
B.a.j(this.c,new A.f("tribute",o.h(q,0),o.h(q,1),1,B.b,null,A.b([s],t.Y),A.ae([o.h(q,0),o.h(q,1)],t.S)))
if(r.at.length===0)this.F(r.r,c)},
dE(a){var s=this,r=s.a,q=r.Q
if(q===B.J||q===B.G)return!1
if(a>=r.cx){B.a.j(s.c,new A.f("timeUp",-1,-1,0,B.b,null,B.b,B.d))
s.ah();++r.ch
return!0}if(a<r.CW)return!1
switch(q.a){case 2:s.bT(a)
break
case 0:s.bO(a)
break
default:s.a_(a)}++r.ch
return!0},
bO(a){var s,r,q,p,o,n=this.a,m=n.b
n=J.z(B.a.gp(n.at),0)
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].c
for(n=s.length,r=0,q=1;q<n;++q){m=s[q]
p=m.e!=null
if(p&&m.b==null)m=50
else if(p)m=20
else m=m.d!=null?15:m.c
if(!(r>=0&&r<n))return A.a(s,r)
p=s[r]
o=p.e!=null
if(o&&p.b==null)p=50
else if(o)p=20
else p=p.d!=null?15:p.c
if(m<p)r=q}this.cE(0,r,a)},
a_(a){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.r,i=k.b
if(!(j>=0&&j<i.length))return A.a(i,j)
s=i[j]
i=s.Q
B.a.j(l.c,new A.f("timeout",j,-1,0,B.b,null,B.b,B.d))
if(l.ao(j,B.L,a)!=null){r=A.bA(k.a8(),s.c)
q=A.l(r)
p=q.i("n<1>")
o=A.m(new A.n(r,q.i("j(1)").a(new A.fw()),p),p.i("e.E"))
B.a.R(o,new A.fx())
n=J.au(B.a.gp(o))
m=B.a.bs(l.aQ(j),new A.fy(j))
r=t.z
l.aw(j,A.q(["c",A.b([n.gJ()],t.s),"g",m],r,r),a)}s.Q=i+1},
aQ(a){var s,r,q,p=this.a,o=p.b,n=o.length,m=A.b([],t.t)
for(s=0;s<n;++s){r=B.c.u(a+s*(p.w+n),n)
if(!(r<o.length))return A.a(o,r)
q=o[r]
if(q.d===0&&q.e===0)m.push(r)}return m},
ba(a){var s,r,q,p,o,n,m=this,l=m.a
for(s=m.aQ(a),r=s.length,q=l.b,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=s[p]
if(!(o>=0&&o<q.length))return A.a(q,o)
if(q[o].c.length===0)m.c2(o)}s=l.gT()
n=A.m(s,s.$ti.i("e.E"))
s=n.length
if(s>1)return
if(s===1)m.c2(B.a.gp(n))
m.bL()},
c2(a){var s,r,q
A.d(a)
s=this.a
B.a.j(s.fx,a)
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r=r[a]
q=s.fx.length
r.d=q
r.y=0
B.a.j(this.c,new A.f("finish",a,-1,q,B.b,null,B.b,B.d))},
ah(){var s=this,r=s.a,q=s.aQ(r.r),p=A.m(q,t.S)
B.a.R(p,new A.fn(r,new A.fo(r),q))
B.a.a2(p,s.geo())
s.bL()},
bL(){var s,r,q,p,o,n,m,l=this.a,k=l.fx.length
l.as=null
l.saI(A.E(t.S))
l.Q=B.J
for(s=l.b,r=1;r<=k;++r){q=l.fx
p=r-1
if(!(p<q.length))return A.a(q,p)
p=q[p]
if(!(p>=0&&p<s.length))return A.a(s,p)
o=s[p]
o.w=r
p=o.f
q=r===1
n=q?1:0
o.f=p+(k-r+n)
if(q)++o.r}q=l.a
p=q.go
if(p){n=B.a.gD(l.fx)
if(!(n>=0&&n<s.length))return A.a(s,n)
s[n].e=l.ax}n=this.c
B.a.j(n,new A.f("roundEnd",-1,-1,l.ax,B.b,null,B.b,B.d))
if(p){q=A.l(s)
m=new A.n(s,q.i("j(1)").a(new A.fm()),q.i("n<1>")).gl(0)===1}else m=l.ax>=q.f
if(m){l.Q=B.G
B.a.j(n,new A.f("gameEnd",-1,-1,0,B.b,null,B.b,B.d))}},
ej(){var s,r=this.a,q=r.a,p=q.k1
if(p.a===0||q.k2===0||r.fr>=8||r.ay<3)return
s=this.b
if(s.B(100)>=q.k2)return
this.eY(p.I(0,s.B(p.a)))},
eY(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.a,d=f.aQ(e.r),c=d.length;++e.fr
s=e.b
r=e.r
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r].A("events")
r=f.c
B.a.j(r,new A.f("event",e.r,-1,0,B.b,a.b,B.b,B.d))
switch(a.a){case 0:for(s=d.length,q=0;q<d.length;d.length===s||(0,A.i)(d),++q)f.aU(d[q],2)
break
case 1:e.w=-e.w
break
case 2:f.d2(e.r)
break
case 3:p=B.a.gp(d)
for(r=d.length,o=s.length,q=0;q<r;++q){n=d[q]
if(!(n>=0&&n<o))return A.a(s,n)
m=s[n].c.length
if(!(p>=0&&p<o))return A.a(s,p)
if(m<s[p].c.length)p=n}f.aU(p,1)
break
case 4:e.cy=e.ay+2*c
break
case 5:e.dy=!0
break
case 6:e.db=e.ay+2*c
break
case 7:e.dx=e.ay+2*c
break
case 8:o=t.Y
m=A.b([],o)
for(l=d.length,k=f.b,q=0;q<d.length;d.length===l||(0,A.i)(d),++q){n=d[q]
if(!(n>=0&&n<s.length))return A.a(s,n)
j=s[n].c
m.push(B.a.Z(j,k.B(j.length)))}for(l=t.S,i=0;i<c;i=h){h=i+1
k=h%c
if(!(k<d.length))return A.a(d,k)
g=d[k]
if(!(g>=0&&g<s.length))return A.a(s,g)
k=s[g]
j=k.c
if(!(i<m.length))return A.a(m,i)
B.a.j(j,m[i])
k.y=0
if(!(i<d.length))return A.a(d,i)
k=d[i]
if(!(i<m.length))return A.a(m,i)
j=A.b([m[i]],o)
if(!(i<d.length))return A.a(d,i)
B.a.j(r,new A.f("gift",k,g,1,B.b,null,j,A.ae([d[i],g],l)))}break}}}
A.fk.prototype={
$1(a){return A.d(a)!==this.a.x},
$S:1}
A.fs.prototype={
$1(a){return t.U.a(a).gJ()===this.a},
$S:0}
A.fl.prototype={
$1(a){return t.U.a(a).d===B.k},
$S:0}
A.fv.prototype={
$1(a){return t.U.a(a).d===B.O},
$S:0}
A.ft.prototype={
$1(a){return t.U.a(a).d===B.O},
$S:0}
A.fu.prototype={
$1(a){return t.U.a(a).d===B.k},
$S:0}
A.fq.prototype={
$1(a){return J.z(t.L.a(a),0)===this.a},
$S:5}
A.fr.prototype={
$1(a){return t.U.a(a).gJ()===this.a.h(0,"c")},
$S:0}
A.fw.prototype={
$1(a){return J.M(t.v.a(a))===1},
$S:7}
A.fx.prototype={
$2(a,b){var s=t.v
s.a(a)
s.a(b)
return B.c.K(J.au(a).gbz(),J.au(b).gbz())},
$S:30}
A.fy.prototype={
$1(a){return A.d(a)!==this.a},
$S:1}
A.fo.prototype={
$1(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.U(s[a].c,0,new A.fp(),t.S)},
$S:2}
A.fp.prototype={
$2(a,b){return A.d(a)+t.U.a(b).gbz()},
$S:9}
A.fn.prototype={
$2(a,b){var s,r,q,p
A.d(a)
A.d(b)
s=this.a.b
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a].c.length
if(!(b>=0&&b<r))return A.a(s,b)
p=B.c.K(q,s[b].c.length)
if(p===0){s=this.b
p=J.aG(s.$1(a),s.$1(b))}if(p===0){s=this.c
p=B.c.K(B.a.V(s,a),B.a.V(s,b))}return p},
$S:4}
A.fm.prototype={
$1(a){return t.k.a(a).e===0},
$S:13}
A.fz.prototype={
$1(a){var s=this.a
return J.H(s.$1(a),0)?1048576:s.$1(a)},
$S:2}
A.fA.prototype={
$2(a,b){var s,r,q,p,o=this
A.d(a)
A.d(b)
s=o.a
if(s.go){r=o.b
q=J.aG(r.$1(b),r.$1(a))}else q=0
if(q===0&&s.id){s=o.c
r=o.d
p=s.h(0,r.$1(b))
p.toString
s=s.h(0,r.$1(a))
s.toString
q=B.c.K(p,s)
if(q===0)q=J.aG(r.$1(a),r.$1(b))}if(q===0){s=o.e
q=J.aG(s.$1(b),s.$1(a))}if(q===0){s=o.f
q=J.aG(s.$1(b),s.$1(a))}if(q===0){s=o.r
q=J.aG(s.$1(a),s.$1(b))}return q===0?B.c.K(a,b):q},
$S:4}
A.fE.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].f},
$S:2}
A.fC.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].r},
$S:2}
A.fD.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].w},
$S:2}
A.fB.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].e},
$S:2}
A.fF.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].b},
$S:2}
A.d6.prototype={
a1(a,b){var s,r,q,p
t.L.a(a)
s=this.a
r=s.b.length
q=s.c
p=A.aE(q,0,A.b7(B.c.bC(q.length,r)*r,"count",t.S),A.l(q).c).aR(0)
s.saA(A.b([],t.Y))
this.bi(p)
this.bc(b)},
bc(a){var s,r,q,p,o,n=this.a;++n.ay
n.Q=B.h
s=A.b([],t.u)
for(r=n.b,q=r.length,p=t.Y,o=0;o<r.length;r.length===q||(0,A.i)(r),++o)s.push(A.b([],p))
n.sbe(s)
s=t.S
n.sbd(A.E(s))
n.sar(A.E(s))
s=n.gT()
n.sbg(A.dr(s,s.$ti.i("e.E")))
n.r=n.gT().gp(0)
n.CW=a+n.a.d*1000},
gbp(){var s=this.a
return s.Q===B.h?s.p1:B.d},
a4(a,b,c){var s
if(!J.H(b.h(0,"a"),"flip"))return"unknownAction"
s=this.a
if(s.Q!==B.h)return"wrongPhase"
if(!s.p1.q(0,a))return"notYourTurn"
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
this.cG(a,c)
return null},
cG(a,b){var s,r,q,p,o,n=this.a,m=n.b
if(!(a>=0&&a<m.length))return A.a(m,a)
s=m[a].c
r=n.k4
if(!(a<r.length))return A.a(r,a)
q=r[a]
if(q.length!==0){p=n.a.p2.q(0,B.a9)?2:1
for(;;){if(!(p>0&&s.length>1))break
if(0>=s.length)return A.a(s,-1)
o=s.pop()
B.a.j(q,o)
n.ok.j(0,o.a);--p}}if(0>=s.length)return A.a(s,-1)
o=s.pop()
B.a.j(q,o)
n.p1.H(0,a)
if(!(a<m.length))return A.a(m,a)
m[a].A("played")
B.a.j(this.c,new A.f("flip",a,-1,q.length,A.b([o],t.Y),null,B.b,B.d))
if(n.p1.a===0)this.e5(b)},
e5(a){var s,r,q,p,o,n,m=this,l=m.a,k=A.b([],t.t)
for(s=l.gT(),r=s.$ti,s=new A.az(s.a(),r.i("az<1>")),r=r.c;s.m();){q=s.b
if(q==null)q=r.a(q)
if(!l.y.q(0,q))k.push(q)}p=new A.B(k,t.dF.a(new A.eh(l)),t.fV).ag(0,B.a2)
s=t.dD
o=A.m(new A.n(k,t.fT.a(new A.ei(l,p)),s),s.i("e.E"))
if(o.length===1)return m.de(B.a.gp(o),a)
k=A.l(o)
s=k.i("n<1>")
n=A.dr(new A.n(o,k.i("j(1)").a(new A.ej(l)),s),s.i("e.E"))
if(n.a<2){k=A.dk(n,t.S)
if(k==null){k=m.b.B(o.length)
if(!(k>=0&&k<o.length))return A.a(o,k)
k=o[k]}return m.de(k,a)}l.sbg(n)
k=A.E(t.S)
for(s=l.gT(),r=s.$ti,s=new A.az(s.a(),r.i("az<1>")),r=r.c;s.m();){q=s.b
if(q==null)q=r.a(q)
if(!n.q(0,q))k.j(0,q)}l.sar(k)
l.CW=a+l.a.d*1000
for(k=A.lb(n,n.r,A.r(n).c),s=l.b,r=k.$ti.c;k.m();){q=k.d
if(q==null)q=r.a(q)
if(q>>>0!==q||q>=s.length)return A.a(s,q)
s[q].A("wars")}B.a.j(m.c,new A.f("war",-1,-1,p,B.b,null,B.b,B.d))},
de(a,b){var s,r,q,p,o=this,n=o.a,m=A.b([],t.Y)
for(s=n.k4,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)B.a.E(m,s[q])
B.a.al(m,o.b)
s=n.b
if(!(a>=0&&a<s.length))return A.a(s,a)
B.a.f2(s[a].c,0,m)
n.sbe(A.b([],t.u))
r=t.S
n.sbd(A.E(r))
n.sar(A.E(r))
B.a.j(o.c,new A.f("take",a,-1,m.length,B.b,null,B.b,B.d))
m=n.gT()
m=A.m(m,m.$ti.i("e.E"))
r=m.length
q=0
for(;q<m.length;m.length===r||(0,A.i)(m),++q){p=m[q]
if(!(p>=0&&p<s.length))return A.a(s,p)
if(s[p].c.length===0)o.bP(p,"empty")}if(!o.aX())o.bc(b)},
bn(a){var s,r=this.a,q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q=q[a].c.length
r=r.k4
s=r.length
if(s===0)r=0
else{if(!(a<s))return A.a(r,a)
r=r[a].length}return-q-r},
a_(a){var s,r,q,p,o,n=this.a,m=n.p1
m=A.m(m,A.r(m).c)
s=m.length
n=n.b
r=this.c
q=0
for(;q<m.length;m.length===s||(0,A.i)(m),++q){p=m[q]
if(!(p>=0&&p<n.length))return A.a(n,p)
o=n[p].Q
B.a.j(r,new A.f("timeout",p,-1,0,B.b,null,B.b,B.d))
this.cG(p,a)
if(!(p<n.length))return A.a(n,p)
n[p].Q=o+1}}}
A.eh.prototype={
$1(a){var s
A.d(a)
s=this.a.k4
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.gD(s[a]).c},
$S:2}
A.ei.prototype={
$1(a){var s
A.d(a)
s=this.a.k4
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.gD(s[a]).c===this.b},
$S:1}
A.ej.prototype={
$1(a){var s
A.d(a)
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].c.length!==0},
$S:1}
A.d8.prototype={
a1(a,b){var s,r,q,p,o,n,m
t.L.a(a)
s=this.a
r=A.b([],t.p)
for(q=s.b,p=q.length,o=s.a.c,n=t.S,m=0;m<q.length;q.length===p||(0,A.i)(q),++m)r.push(A.a7(o,0,!1,n))
s.saC(r)
r=this.b.B(q.length)
s.p3=0
this.F(r,b)},
a4(a,b,c){var s,r,q,p,o=this,n=o.P(a,b)
if(n!=null)return n
s=o.a
switch(b.h(0,"a")){case"roll":if(s.p3>0)return"alreadyRolled"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
o.b9(a,c)
return null
case"move":if(s.p3===0)return"mustRoll"
q=b.h(0,"h")
r=!0
if(A.a9(q))if(!(q<0)){r=s.p2
if(!(a>=0&&a<r.length))return A.a(r,a)
r=q>=J.M(r[a])}if(r)return"badTarget"
p=A.eb(s.p2,a,q,s.p3,s.a.p2.q(0,B.E))
if(p<0)return"cannotMove"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
o.bW(a,q,p,c)
return null}return"unknownAction"},
b9(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=1+l.b.B(6)
k.p3=j
s=l.c
B.a.j(s,new A.f("roll",a,-1,j,B.b,null,B.b,B.d))
if(k.p3===6){j=k.b
if(!(a>=0&&a<j.length))return A.a(j,a)
j[a].A("sixes")}j=k.a
r=j.p2
q=A.kj(k.p2,a,k.p3,r.q(0,B.E))
p=q.length
if(p===0){B.a.j(s,new A.f("pass",a,-1,0,B.b,"stuck",B.b,B.d))
l.cn(a,b)}else{s=A.E(t.S)
for(o=0;o<q.length;q.length===p||(0,A.i)(q),++o){n=q[o]
m=k.p2
if(!(a>=0&&a<m.length))return A.a(m,a)
s.j(0,J.z(m[a],n))}if(s.a===1)l.bW(a,B.a.gp(q),A.eb(k.p2,a,B.a.gp(q),k.p3,r.q(0,B.E)),b)
else k.CW=b+j.d*1000}},
bW(a,b,c,d){var s,r,q,p,o,n,m,l,k=this,j=k.a,i=j.b,h=i.length,g=j.p2
if(!(a>=0&&a<g.length))return A.a(g,a)
s=J.z(g[a],b)
g=j.p2
if(!(a<g.length))return A.a(g,a)
J.ah(g[a],b,c)
if(!(a<i.length))return A.a(i,a)
i[a].A("played")
g=k.c
B.a.j(g,new A.f("move",a,b,c,B.b,""+s,B.b,B.d))
r=A.oF(a,h,c)
q=h===2
p=r>=0
o=0
for(;;){if(!(o<h&&p))break
A:{if(o===a)break A
n=o*2
m=0
for(;;){l=j.p2
if(!(o<l.length))return A.a(l,o)
if(!(m<J.M(l[o])))break
B:{l=j.p2
if(!(o<l.length))return A.a(l,o)
l=J.z(l[o],m)
if(l<1||l>56)l=-1
else l=B.c.u((q?n:o)*14+l-1,56)
if(l!==r)break B
l=j.p2
if(!(o<l.length))return A.a(l,o)
B.a.j(g,new A.f("capture",a,o,m,B.b,""+J.z(l[o],m),B.b,B.d))
l=j.p2
if(!(o<l.length))return A.a(l,o)
J.ah(l[o],m,0)
if(!(a<i.length))return A.a(i,a)
i[a].A("captures")}++m}}++o}if(c===62){B.a.j(g,new A.f("home",a,-1,b,B.b,null,B.b,B.d))
i=j.p2
if(!(a<i.length))return A.a(i,a)
if(J.kw(i[a],new A.eK())){k.ad(a)
if(k.aX())return}}k.cn(a,d)},
cn(a,b){var s,r=this.a
if(r.p3===6){s=r.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=s.d===0&&s.e===0}else s=!1
s=s?a:this.M(a)
r.p3=0
this.F(s,b)
return null},
bn(a){var s=this.a.p2
if(!(a>=0&&a<s.length))return A.a(s,a)
return J.m5(J.m7(s[a],0,new A.eL(),t.S))},
a_(a){var s,r,q,p,o=this,n=o.a,m=n.r,l=n.b
if(!(m>=0&&m<l.length))return A.a(l,m)
s=l[m].Q
r=n.ay
B.a.j(o.c,new A.f("timeout",m,-1,0,B.b,null,B.b,B.d))
if(n.p3===0)o.b9(m,a)
if(n.Q===B.h&&n.ay===r&&n.p3>0){q=n.a.p2
p=B.a.gp(A.kj(n.p2,m,n.p3,q.q(0,B.E)))
o.bW(m,p,A.eb(n.p2,m,p,n.p3,q.q(0,B.E)),a)}if(!(m<l.length))return A.a(l,m)
l[m].Q=s+1}}
A.eK.prototype={
$1(a){return A.d(a)===62},
$S:1}
A.eL.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.df.prototype={
gbb(){var s=this.a.RG.h(0,"st")
return s==null?0:s},
bm(a,b){var s
t.L.a(a)
s=a.length===2?B.a.gD(a):this.b.B(2)
this.a.RG.k(0,"st",s)
this.F(s,b)},
a0(a){this.ad(a)
this.ad(1-a)
this.b4()},
bk(a,b){var s=this.a
s.RG.k(0,"mf",a)
s.RG.k(0,"mt",b)},
aE(a,b,c){return"drawDisabled"},
ao(a,b,c){return"cannotPass"}}
A.de.prototype={
a1(a,b){var s
t.L.a(a)
s=this.a
s.saC(A.ow())
s=s.RG
s.H(0,"mf")
s.H(0,"mt")
s.k(0,"q",0)
this.bm(a,b)},
a4(a,b,c){var s,r,q,p,o,n=this.P(a,b)
if(n!=null)return n
if(!J.H(b.h(0,"a"),"move"))return"unknownAction"
s=b.h(0,"path")
if(t.j.b(s)){r=J.w(s)
r=r.gl(s)<2||r.G(s,new A.eW())}else r=!0
if(r)return"badTarget"
q=J.m6(s,t.S)
r=this.a
p=A.e9(r.p2,a)
o=B.a.Y(p,new A.eX(q))
if(o<0)return B.a.G(p,new A.eY())?"mustCapture":"badMove"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
if(!(o<p.length))return A.a(p,o)
this.cR(a,p[o],c)
return null},
cR(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this
t.b.a(b)
s=i.a
r=s.p2
q=b.a
p=J.aa(q)
o=p.gp(q)
n=p.gD(q)
q=B.c.O(o,10)
if(!(q>=0&&q<r.length))return A.a(r,q)
m=J.z(r[q],B.c.u(o,10))<3
A.kh(r,b)
s.x=a
i.bk(o,n)
q=s.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q[a].A("played")
p=i.c
B.a.j(p,new A.f("move",a,n,o,B.b,null,B.b,B.d))
l=b.b
k=J.w(l)
if(k.ga7(l)){if(!(a<q.length))return A.a(q,a)
q[a].aF("jumps",k.gl(l))
B.a.j(p,new A.f("take",a,-1,k.gl(l),B.b,null,B.b,B.d))}if(m){j=B.c.O(n,10)
if(!(j>=0&&j<r.length))return A.a(r,j)
j=J.z(r[j],B.c.u(n,10))>=3}else j=!1
if(j){if(!(a<q.length))return A.a(q,a)
q[a].A("kings")
B.a.j(p,new A.f("crown",a,n,0,B.b,null,B.b,B.d))}q=s.RG
if(k.ga7(l)||m)l=0
else{l=s.RG.h(0,"q")
l=(l==null?0:l)+1}q.k(0,"q",l)
q=1-a
if(A.e9(r,q).length===0){i.a0(a)
return}l=s.RG.h(0,"q")
l.toString
if(l>=50){B.a.j(p,new A.f("event",-1,-1,0,B.b,"quiet",B.b,B.d))
i.cq()
return}i.F(q,c)},
cq(){var s=this,r=s.a,q=A.lH(r.p2,0),p=A.lH(r.p2,1)
if(q===p)s.a0(1-s.gbb())
else s.a0(q>p?0:1)},
ah(){return this.cq()},
a_(a){var s,r,q,p=this,o=p.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(p.c,new A.f("timeout",n,-1,0,B.b,null,B.b,B.d))
r=A.e9(o.p2,n)
q=p.b.B(r.length)
if(!(q>=0&&q<r.length))return A.a(r,q)
p.cR(n,r[q],a)
if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1}}
A.eW.prototype={
$1(a){return!A.a9(a)},
$S:42}
A.eX.prototype={
$1(a){return A.mt(t.b.a(a).a,this.a)},
$S:27}
A.eY.prototype={
$1(a){return J.eg(t.b.a(a).b)},
$S:27}
A.dK.prototype={
a1(a,b){var s
t.L.a(a)
s=this.a
s.saC(A.oY())
s=s.RG
s.H(0,"mf")
s.H(0,"mt")
this.bm(a,b)},
a4(a,b,c){var s,r,q=this.P(a,b)
if(q!=null)return q
if(!J.H(b.h(0,"a"),"drop"))return"unknownAction"
s=b.h(0,"k")
if(!A.a9(s)||s<0||s>=64)return"badTarget"
r=this.a
if(A.jF(r.p2,B.c.O(s,8),B.c.u(s,8),a+1).length===0)return"badMove"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
this.b7(a,s,c)
return null},
b7(a,b,c){var s,r,q=this,p=q.a,o=p.p2,n=B.c.O(b,8),m=B.c.u(b,8),l=a+1,k=A.jF(o,n,m,l)
if(!(n>=0&&n<o.length))return A.a(o,n)
J.ah(o[n],m,l)
for(n=k.length,s=0;s<k.length;k.length===n||(0,A.i)(k),++s){r=k[s]
m=B.c.O(r,8)
if(!(m>=0&&m<o.length))return A.a(o,m)
J.ah(o[m],B.c.u(r,8),l)}p.x=a
q.bk(b,b)
n=p.b
if(!(a>=0&&a<n.length))return A.a(n,a)
n=n[a]
n.A("played")
n.aF("flips",k.length)
n=q.c
B.a.j(n,new A.f("drop",a,b,k.length,B.b,null,B.b,B.d))
if(A.ee(o,2-a).length!==0)q.F(1-a,c)
else if(A.ee(o,l).length!==0){B.a.j(n,new A.f("pass",1-a,-1,0,B.b,null,B.b,B.d))
q.F(a,c)}else q.cp()},
cp(){var s,r=this,q=r.a,p=A.ed(q.p2,1),o=A.ed(q.p2,2)
if(p!==o){s=p>o?0:1
if(A.ed(q.p2,2-s)===0){q=q.b
if(!(s<q.length))return A.a(q,s)
q[s].A("wipeouts")}r.a0(s)}else r.a0(1-r.gbb())},
ah(){return this.cp()},
a_(a){var s,r,q,p=this,o=p.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(p.c,new A.f("timeout",n,-1,0,B.b,null,B.b,B.d))
r=A.ee(o.p2,n+1)
q=p.b.B(r.length)
if(!(q>=0&&q<r.length))return A.a(r,q)
p.b7(n,r[q],a)
if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1}}
A.du.prototype={
a1(a,b){var s,r,q,p
t.L.a(a)
s=this.a
r=A.b([],t.p)
for(q=t.S,p=0;p<15;++p)r.push(A.a7(15,0,!1,q))
s.saC(r)
s.RG.ak(0,new A.h4())
this.bm(a,b)},
a4(a,b,c){var s,r,q,p,o=this.P(a,b)
if(o!=null)return o
if(!J.H(b.h(0,"a"),"drop"))return"unknownAction"
s=b.h(0,"k")
if(!A.a9(s)||s<0||s>=225)return"badTarget"
r=this.a
q=r.p2
p=B.c.O(s,15)
if(!(p>=0&&p<q.length))return A.a(q,p)
if(J.z(q[p],B.c.u(s,15))!==0)return"taken"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
this.b7(a,s,c)
return null},
b7(a,b,c){var s,r,q,p=this,o=p.a,n=B.c.O(b,15),m=B.c.u(b,15),l=o.p2
if(!(n>=0&&n<l.length))return A.a(l,n)
J.ah(l[n],m,a+1)
o.x=a
p.bk(b,b)
l=o.b
if(!(a>=0&&a<l.length))return A.a(l,a)
l[a].A("played")
s=p.c
B.a.j(s,new A.f("drop",a,b,0,B.b,null,B.b,B.d))
r=A.oT(o.p2,n,m)
if(r.length!==0){for(q=0;q<r.length;++q)o.RG.k(0,"ln"+q,r[q])
if(!(a<l.length))return A.a(l,a)
l[a].A("fives")
B.a.j(s,new A.f("line",a,-1,r.length,B.b,null,B.b,B.d))
p.a0(a)
return}if(B.a.X(o.p2,new A.h3())){B.a.j(s,new A.f("event",-1,-1,0,B.b,"full",B.b,B.d))
p.a0(1-p.gbb())
return}p.F(1-a,c)},
ah(){return this.a0(1-this.gbb())},
a_(a){var s,r=this,q=r.a,p=q.r,o=q.b
if(!(p>=0&&p<o.length))return A.a(o,p)
s=o[p].Q
B.a.j(r.c,new A.f("timeout",p,-1,0,B.b,null,B.b,B.d))
r.b7(p,A.kn(q.p2,r.b),a)
if(!(p<o.length))return A.a(o,p)
o[p].Q=s+1}}
A.h4.prototype={
$2(a,b){A.v(a)
A.d(b)
return B.e.cj(a,"ln")||a==="mf"||a==="mt"},
$S:44}
A.h3.prototype={
$1(a){return!J.d1(t.L.a(a),0)},
$S:5}
A.dD.prototype={
a1(a,b){var s,r
t.L.a(a)
s=this.a
r=this.b
s.saC(A.b([A.lN(r),A.lN(r)],t.p))
s=s.RG
s.H(0,"mf")
s.H(0,"mt")
this.bm(a,b)},
a4(a,b,c){var s,r,q,p,o=this.P(a,b)
if(o!=null)return o
if(!J.H(b.h(0,"a"),"fire"))return"unknownAction"
s=b.h(0,"k")
if(!A.a9(s)||s<0||s>=100)return"badTarget"
r=this.a
q=r.p2
p=1-a
if(!(p>=0&&p<q.length))return A.a(q,p)
if(J.z(q[p],s)>=10)return"taken"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
this.cF(a,s,c)
return null},
cF(a,b,c){var s,r,q,p=this,o=p.a,n=o.p2,m=1-a
if(!(m>=0&&m<n.length))return A.a(n,m)
s=n[m]
n=J.w(s)
r=n.h(s,b)
n.k(s,b,n.h(s,b)+10)
o.x=a
p.bk(m,b)
q=o.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q[a].A("played")
if(r===0){B.a.j(p.c,new A.f("miss",a,b,0,B.b,null,B.b,B.d))
p.F(m,c)
return}if(!(a<q.length))return A.a(q,a)
q[a].A("hits")
m=p.c
B.a.j(m,new A.f("hit",a,b,r,B.b,null,B.b,B.d))
if(!n.q(s,r)){if(!(a<q.length))return A.a(q,a)
q[a].A("sunk")
B.a.j(m,new A.f("sunk",a,b,r,B.b,null,B.b,B.d))}if(!A.oU(s)){p.a0(a)
return}p.F(a,c)},
ah(){var s=this,r=new A.h5(s),q=r.$1(0),p=r.$1(1)
if(q===p)s.a0(1-s.gbb())
else s.a0(q>p?0:1)},
a_(a){var s,r,q,p,o,n=this,m=n.a,l=m.r,k=m.b
if(!(l>=0&&l<k.length))return A.a(k,l)
s=k[l].Q
B.a.j(n.c,new A.f("timeout",l,-1,0,B.b,null,B.b,B.d))
r=A.b([],t.t)
for(q=1-l,p=0;p<100;++p){o=m.p2
if(!(q>=0&&q<o.length))return A.a(o,q)
if(J.z(o[q],p)<10)r.push(p)}q=n.b.B(r.length)
if(!(q>=0&&q<r.length))return A.a(r,q)
n.cF(l,r[q],a)
if(!(l<k.length))return A.a(k,l)
k[l].Q=s+1}}
A.h5.prototype={
$1(a){var s=this.a.a.p2
if(!(a<s.length))return A.a(s,a)
return J.ky(s[a],new A.h6()).gl(0)},
$S:2}
A.h6.prototype={
$1(a){A.d(a)
return a>0&&a<10},
$S:1}
A.dT.prototype={
a1(a,b){var s,r,q,p,o
t.L.a(a)
s=this.a
r=s.b.length
q=A.b([],t.p)
for(p=t.S,o=0;o<r;++o)q.push(A.a7(13,-1,!1,p))
s.saC(q)
this.a6(a.length!==0?B.a.gD(a):this.b.B(r),b)},
a6(a,b){var s,r
for(s=this.a,r=0;r<5;++r)s.RG.k(0,"d"+r,0)
s.RG.k(0,"rl",0)
this.F(a,b)},
gcv(){var s,r,q,p=A.b([],t.t)
for(s=this.a,r=0;r<5;++r){q=s.RG.h(0,"d"+r)
p.push(q==null?0:q)}return p},
a4(a,b,c){var s,r,q,p,o,n=this,m="badTarget",l=n.P(a,b)
if(l!=null)return l
s=n.a
r=s.RG.h(0,"rl")
if(r==null)r=0
switch(b.h(0,"a")){case"roll":if(r>=3)return"noRollLeft"
q=A.a9(b.h(0,"h"))?A.d(b.h(0,"h")):0
p=!0
if(q>=0)if(q<=31)p=r>0&&q===31
if(p)return m
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
n.b9(a,r===0?0:q)
return null
case"score":o=b.h(0,"k")
if(r===0)return"mustRoll"
p=!0
if(A.a9(o))if(!(o<0))if(!(o>=13)){p=s.p2
if(!(a>=0&&a<p.length))return A.a(p,a)
p=J.z(p[a],o)>=0}if(p)return m
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
n.cD(a,o,c)
return null}return"unknownAction"},
b9(a,b){var s,r,q,p=this.a
for(s=this.b,r=0;r<5;++r)if((b&B.c.da(1,r))>>>0===0)p.RG.k(0,"d"+r,1+s.B(6))
s=p.RG
q=s.h(0,"rl")
s.k(0,"rl",(q==null?0:q)+1)
p.RG.k(0,"hd",b)
s=p.RG.h(0,"rl")
s.toString
B.a.j(this.c,new A.f("roll",a,-1,s,B.b,null,B.b,B.d))},
cD(a,b,c){var s,r,q,p=this,o=p.a,n=A.kr(p.gcv(),b),m=o.p2
if(!(a>=0&&a<m.length))return A.a(m,a)
s=m[a]
r=A.ks(s)
J.ah(s,b,n)
o.x=a
m=o.b
if(!(a<m.length))return A.a(m,a)
m[a].A("played")
if(b===11&&n>0){if(!(a<m.length))return A.a(m,a)
m[a].A("yams")}if(r<63&&A.ks(s)>=63){if(!(a<m.length))return A.a(m,a)
m[a].A("bonus")}B.a.j(p.c,new A.f("score",a,b,n,B.b,null,B.b,B.d))
q=m.length
if(B.a.X(o.p2,new A.iz())){p.cr()
return}p.a6(B.c.u(a+1,q),c)},
cr(){return this.aP(new A.iy(this))},
ah(){return this.cr()},
a_(a){var s,r,q=this,p=q.a,o=p.r,n=p.b
if(!(o>=0&&o<n.length))return A.a(n,o)
s=n[o].Q
B.a.j(q.c,new A.f("timeout",o,-1,0,B.b,null,B.b,B.d))
r=p.RG.h(0,"rl")
if((r==null?0:r)===0)q.b9(o,0)
r=p.p2
if(!(o<r.length))return A.a(r,o)
q.cD(o,A.jJ(r[o],q.gcv()),a)
if(!(o<n.length))return A.a(n,o)
n[o].Q=s+1},
aE(a,b,c){return"drawDisabled"},
ao(a,b,c){return"cannotPass"}}
A.iz.prototype={
$1(a){return!J.d1(t.L.a(a),-1)},
$S:5}
A.iy.prototype={
$1(a){var s=this.a.a.p2
if(!(a>=0&&a<s.length))return A.a(s,a)
return-A.p5(s[a])},
$S:2}
A.ds.prototype={
a1(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
t.L.a(a)
s=g.a
r=s.gT()
q=A.m(r,r.$ti.i("e.E"))
for(r=s.a.c,p=s.b,o=0;o<r;++o)for(n=q.length,m=0;m<q.length;q.length===n||(0,A.i)(q),++m){l=q[m]
if(!(l>=0&&l<p.length))return A.a(p,l)
k=p[l].c
j=s.c
if(0>=j.length)return A.a(j,-1)
B.a.j(k,j.pop())}p=g.c
B.a.j(p,new A.f("deal",-1,-1,r,B.b,null,B.b,B.d))
i=B.a.f6(s.c,new A.h_())
h=B.a.Z(s.c,i)
r=t.Y
s.saL(A.b([A.b([h],r)],t.u))
B.a.j(p,new A.f("flipFirst",-1,-1,0,A.b([h],r),null,B.b,B.d))
r=g.b.B(q.length)
if(!(r>=0&&r<q.length))return A.a(q,r)
g.a6(q[r],b)},
e1(a){var s=this.a
if(s.a.p2.q(0,B.P)){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=B.a.G(s[a].c,new A.fY(this))}else s=!1
return s},
a6(a,b){var s=this
s.F(a,b)
if(s.a.id>0&&!s.e1(a))s.cX(b)},
cX(a){var s,r,q,p,o=this,n=o.a,m=n.r,l=n.id,k=n.a.a.c===B.m&&n.k1===2
n.k1=n.id=0
o.aU(m,l)
B.a.j(o.c,new A.f("attackHit",n.x,m,l,B.b,null,B.b,B.d))
if(k){s=n.a8()
r=n.b
if(!(m>=0&&m<r.length))return A.a(r,m)
r=A.bA(s,r[m].c).length!==0
s=r}else s=!1
if(s){o.F(m,a)
s=A.E(t.S)
r=n.b
if(!(m>=0&&m<r.length))return A.a(r,m)
r=r[m].c
q=r.length
p=0
for(;p<r.length;r.length===q||(0,A.i)(r),++p)s.j(0,r[p].a)
n.saI(s)
return}o.a6(o.M(m),a)},
aw(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=null,b=d.P(a,a0)
if(b!=null)return b
s=d.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=d.aO(a,a0.h(0,"c"))
if(p==null)return"notInHand"
o=A.c_(s.a8(),p)
if(o!=null)return o
n=B.a.Y(p,new A.fZ(s))
if(n>0)B.a.f1(p,0,B.a.Z(p,n))
m=B.a.gp(p)
l=A.cY(m)
k=a0.h(0,"s")
j=A.a9(k)&&k>=0&&k<=3
r=l.e
if(r&&!j&&q.c.length>1)return"needSuit"
if(J.H(a0.h(0,"call"),!0)&&q.c.length-p.length===1)d.bG(a,a1)
d.bK(a,p)
B.a.j(s.e,p)
if(r)i=j?k:d.b.B(4)
else i=-1
s.go=i
s.x=a
while(i=s.e,i.length>5)B.a.E(s.d,B.a.Z(i,0))
i=l.a
h=i>0
if(h)q.A("attacks")
if(h&&s.id>0)q.A("stacks")
if(i>=6)q.A("bigPlus")
if(i>=15)q.A("plus15")
if(h||l.b||l.c||r||l.d)q.A("powers")
g=p.length
r=r?""+s.go:c
f=d.c
B.a.j(f,new A.f("play",a,-1,g,p,r,B.b,B.d))
if(h){s.id+=i
s.k1=i}if(q.c.length===0){if(m.e!=null&&m.b==null&&s.a.p2.q(0,B.T))d.bP(a,"black")
else d.ad(a)
if(d.aX())return c}d.aN(a,a1)
r=l.c
if(r){i=-s.w
s.w=i
B.a.j(f,new A.f("reverse",a,-1,i,B.b,c,B.b,B.d))}if(h)B.a.j(f,new A.f("attack",a,d.M(a),s.id,B.b,c,B.b,B.d))
if(q.d===0&&q.e===0)if(!l.d)r=r&&s.gT().gl(0)===2
else r=!0
else r=!1
if(r)d.a6(a,a1)
else if(l.b){e=d.M(a)
B.a.j(f,new A.f("blocked",a,e,0,B.b,c,B.b,B.d))
d.a6(d.M(e),a1)}else d.a6(d.M(a),a1)
return c},
aE(a,b,c){var s,r,q,p,o,n=this,m=n.P(a,b)
if(m!=null)return m
s=n.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
if(s.z.a!==0)return"alreadyDrew"
q.Q=0
if(s.id>0){n.cX(c)
return null}p=s.a.p2.q(0,B.U)?10:1
for(r=t.S,o=0;o<p;++o){if(n.aU(a,1)===0)break
s.saI(A.ae([B.a.gD(q.c).a],r))
if(A.bA(s.a8(),q.c).length!==0)return null}B.a.j(n.c,new A.f("pass",a,-1,0,B.b,"drew",B.b,B.d))
n.a6(n.M(a),c)
return null},
ao(a,b,c){var s,r=this,q=r.P(a,b)
if(q!=null)return q
s=r.a
if(s.z.a===0)return"mustDraw"
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
B.a.j(r.c,new A.f("pass",a,-1,0,B.b,null,B.b,B.d))
r.a6(r.M(a),c)
return null},
a_(a){var s,r,q=this,p=q.a,o=p.r,n=p.b
if(!(o>=0&&o<n.length))return A.a(n,o)
s=n[o].Q
r=p.ay
B.a.j(q.c,new A.f("timeout",o,-1,0,B.b,null,B.b,B.d))
if(p.z.a===0)q.aE(o,B.L,a)
if(p.Q===B.h&&p.ay===r)q.ao(o,B.L,a)
if(!(o<n.length))return A.a(n,o)
n[o].Q=s+1}}
A.h_.prototype={
$1(a){var s
t.U.a(a)
s=A.cY(a)
return a.e==null&&s.a===0&&!s.b&&!s.c&&!s.d&&!s.e},
$S:0}
A.fY.prototype={
$1(a){return A.cY(t.U.a(a)).a===this.a.a.k1},
$S:0}
A.fZ.prototype={
$1(a){t.U.a(a)
return A.c_(this.a.a8(),A.b([a],t.Y))==null},
$S:0}
A.dt.prototype={
a1(a,b){var s,r,q,p=this
t.L.a(a)
s=p.a
p.bi(s.c)
for(s=s.b,r=0;q=s.length,r<q;++r)p.d_(r)
p.F(p.b.B(q),b)},
d_(a){var s,r,q,p,o,n,m,l,k,j=this.a,i=A.D(t.S,t.v),h=j.b
if(!(a>=0&&a<h.length))return A.a(h,a)
s=h[a].c
r=s.length
q=t.Y
p=0
for(;p<s.length;s.length===r||(0,A.i)(s),++p){o=s[p]
n=o.c
m=i.h(0,n)
if(m==null){m=A.b([],q)
i.k(0,n,m)
n=m}else n=m
B.a.j(n,o)}for(s=i.$ti.i("am<2>"),r=s.i("j(e.E)").a(new A.h1()),q=new A.am(i,s).gv(0),s=new A.a4(q,r,s.i("a4<e.E>")),r=this.c;s.m();){n=q.gn()
if(!(a<h.length))return A.a(h,a)
m=h[a].c
l=J.w(n)
k=A.l(m).i("j(1)").a(l.gae(n))
m.$flags&1&&A.a2(m,16)
B.a.d5(m,k,!0)
B.a.E(j.d,n)
B.a.j(j.k3,l.gp(n).c)
B.a.j(r,new A.f("quads",a,-1,l.gp(n).c,n,null,B.b,B.d))}},
a4(a,b,c){var s
switch(b.h(0,"a")){case"play":s=this.aw(a,b,c)
break
case"doubt":s=this.cz(a,b,c)
break
default:s="unknownAction"
break}return s},
aw(a,b,c){var s,r,q,p,o,n,m=this,l=m.P(a,b)
if(l!=null)return l
s=m.a
r=s.x
q=m.aO(a,b.h(0,"c"))
if(q==null)return"notInHand"
p=s.k2
if(p===0){o=b.h(0,"r")
if(!A.a9(o)||o<2||o>14)return"needRank"
if(B.a.q(s.k3,o))return"deadRank"
p=o}if(r>=0){n=s.b
if(!(r<n.length))return A.a(n,r)
n=n[r]
n=n.d===0&&n.e===0&&n.c.length===0}else n=!1
if(n){m.ad(r)
if(m.aX())return null}m.bK(a,q)
B.a.j(s.e,q)
s.k2=p
s.x=a
B.a.j(m.c,new A.f("lay",a,-1,q.length,B.b,""+p,q,A.ae([a],t.S)))
m.F(m.M(a),c)
return null},
cz(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=h.x
if(h.Q!==B.h)return"wrongPhase"
if(h.k2===0||g<0)return"nothingToDoubt"
if(a!==g){s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=!(s.d===0&&s.e===0)}else s=!0
if(s)return"badTarget"
if(b.h(0,"v")!=null&&!J.H(b.h(0,"v"),h.e.length))return"stale"
r=B.a.gD(h.e)
q=J.kv(r,new A.h0(h))
p=q?g:a
s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
o=s[a]
o.Q=0
o.A(q?"caught":"wrongDoubts")
o=q?1:0
n=i.c
B.a.j(n,new A.f("doubt",a,g,o,r,""+h.k2,B.b,B.d))
o=A.b([],t.Y)
for(m=h.e,l=m.length,k=0;k<m.length;m.length===l||(0,A.i)(m),++k)B.a.E(o,m[k])
h.saL(A.b([],t.u))
h.k2=0
h.x=-1
if(!q){if(!(g>=0&&g<s.length))return A.a(s,g)
m=s[g].c.length===0}else m=!1
if(m)i.ad(g)
if(!(p>=0&&p<s.length))return A.a(s,p)
B.a.E(s[p].c,o)
B.a.j(n,new A.f("pickup",p,-1,o.length,B.b,null,o,A.ae([p],t.S)))
i.d_(p)
if(!(p<s.length))return A.a(s,p)
if(s[p].c.length===0)i.ad(p)
if(i.aX())return null
j=q?a:g
if(!(j>=0&&j<s.length))return A.a(s,j)
s=s[j]
i.F(s.d===0&&s.e===0?j:i.M(j),c)
return null},
a_(a){var s,r,q,p,o,n=this,m=n.a,l=m.r,k=m.b
if(!(l>=0&&l<k.length))return A.a(k,l)
s=k[l]
r=s.c
s=s.Q
B.a.j(n.c,new A.f("timeout",l,-1,0,B.b,null,B.b,B.d))
q=A.l(r)
p=A.dk(new A.n(r,q.i("j(1)").a(new A.h2(m)),q.i("n<1>")),t.U)
if(m.k2>0&&p==null)n.cz(l,B.L,a)
else{o=p==null?B.a.gp(r):p
q=t.z
n.aw(l,A.q(["c",A.b([o.gJ()],t.s),"r",o.c],q,q),a)}if(!(l<k.length))return A.a(k,l)
k[l].Q=s+1}}
A.h1.prototype={
$1(a){return J.M(t.v.a(a))===4},
$S:7}
A.h0.prototype={
$1(a){return t.U.a(a).c!==this.a.k2},
$S:0}
A.h2.prototype={
$1(a){return t.U.a(a).c===this.a.k2},
$S:0}
A.cC.prototype={
gaY(){var s=this.a.RG.h(0,"tr")
return s==null?-1:s},
c_(a,b){},
gbo(){var s,r,q,p,o,n=this.a,m=n.b.length,l=n.RG.h(0,"lead")
if(l==null)l=0
s=A.b([],t.Y)
for(r=0;r<m;++r){q=n.k4
p=q.length
if(p===m){o=B.c.u(l+r,m)
if(!(o<p))return A.a(q,o)
o=q[o].length!==0}else o=!1
if(o){o=B.c.u(l+r,m)
if(!(o<p))return A.a(q,o)
s.push(B.a.gp(q[o]))}}return s},
bj(){var s,r,q,p,o=this.a,n=A.b([],t.u)
for(s=o.b,r=s.length,q=t.Y,p=0;p<s.length;s.length===r||(0,A.i)(s),++p)n.push(A.b([],q))
o.sbe(n)
o.sbd(A.E(t.S))
return o},
bZ(a,b){var s
this.bj()
s=this.a.RG
s.k(0,"lead",a)
s.H(0,"hold")
this.F(a,b)},
bU(a,b,c){var s=this.a
s.RG.k(0,"hold",a);++s.ay
s.CW=c+b},
gbp(){return this.a.RG.h(0,"hold")!=null?B.d:A.O.prototype.gbp.call(this)},
aw(a,b,c){var s,r,q=this
if(q.a.RG.h(0,"hold")!=null)return"wrongPhase"
s=q.P(a,b)
if(s!=null)return s
r=q.aO(a,b.h(0,"c"))
if(r==null||r.length!==1)return"notInHand"
if(!B.a.q(q.bV(a),B.a.gp(r)))return"notPlayable"
q.cL(a,B.a.gp(r),c)
return null},
cL(a,b,c){var s,r,q,p,o,n,m=this,l=m.a,k=l.b
if(!(a>=0&&a<k.length))return A.a(k,a)
s=k[a]
B.a.H(s.c,b)
s.Q=0
s.A("played")
r=t.Y
B.a.k(l.k4,a,A.b([b],r))
l.x=a
q=m.c
B.a.j(q,new A.f("play",a,-1,1,A.b([b],r),null,B.b,B.d))
m.c_(a,b)
p=m.gbo()
o=k.length
if(p.length<o){m.F(B.c.u(a+1,o),c)
return}k=l.RG.h(0,"lead")
if(k==null)k=0
n=B.c.u(k+A.jG(p,m.gaY(),m.gd1()),o)
l.x=l.r=n
B.a.j(q,new A.f("trickWon",n,-1,0,p,null,B.b,B.d))
m.bU(1,1400,c)},
e3(a){var s=this,r=s.a,q=r.r,p=s.gbo(),o=r.b,n=B.a.X(o,new A.iu())
B.a.E(r.d,p)
if(!(q>=0&&q<o.length))return A.a(o,q)
o[q].A("tricks")
B.a.j(s.c,new A.f("collect",q,-1,p.length,B.b,null,B.b,B.d))
s.d9(q,p,n)
if(n){s.bj()
r.RG.H(0,"hold")
s.cC(a)}else s.bZ(q,a)},
a_(a){var s,r,q,p,o=this,n=o.a
switch(n.RG.h(0,"hold")){case 1:o.e3(a)
return
case 2:n.RG.H(0,"hold")
o.b6(a)
return}s=n.r
r=n.b
if(!(s>=0&&s<r.length))return A.a(r,s)
q=r[s].Q
B.a.j(o.c,new A.f("timeout",s,-1,0,B.b,null,B.b,B.d))
p=A.m(o.bV(s),t.U)
B.a.R(p,new A.iv(o))
o.cL(s,B.a.gp(p),a)
if(!(s<r.length))return A.a(r,s)
r[s].Q=q+1},
aE(a,b,c){return"drawDisabled"},
ao(a,b,c){return"cannotPass"}}
A.iu.prototype={
$1(a){return t.k.a(a).c.length===0},
$S:13}
A.iv.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return B.c.K(s.b8(a,s.gaY()),s.b8(b,s.gaY()))},
$S:6}
A.c5.prototype={
b8(a,b){return A.e7(t.U.a(a),A.d(b))},
bV(a){var s=this.a
if(s.RG.h(0,"bid")===0){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=A.lF(s[a].c,this.gbo(),this.gaY())}else s=B.b
return s},
a1(a,b){var s
t.L.a(a)
s=this.a
s.saS(A.b([0,0],t.t))
s.RG.k(0,"dealer",this.b.B(4))
this.b6(b)},
b6(a){var s,r,q,p,o,n,m,l,k=this,j=k.a,i=j.RG.h(0,"dealer")
i.toString
s=A.j9(j.a)
B.a.al(s,k.b)
j.saA(s)
s=t.Y
j.saH(A.b([],s))
j.sbr(A.b([0,0],t.t))
for(r=j.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.i)(r),++p)r[p].saB(A.b([],s))
for(o=1;o<=4;++o)for(q=i+o,n=0;n<5;++n){m=B.c.u(q,4)
if(!(m<r.length))return A.a(r,m)
m=r[m].c
l=j.c
if(0>=l.length)return A.a(l,-1)
B.a.j(m,l.pop())}r=j.c
if(0>=r.length)return A.a(r,-1)
j.saL(A.b([A.b([r.pop()],s)],t.u))
s=j.RG
s.k(0,"tr",-1)
s.k(0,"tk",-1)
s.k(0,"bid",1)
s.k(0,"_bel",-1)
s.k(0,"belN",0)
s.k(0,"t0",0)
s.k(0,"t1",0)
s.H(0,"lead")
s.H(0,"hold")
k.bj()
B.a.j(k.c,new A.f("deal",-1,-1,5,B.b,null,B.b,B.d))
k.F(B.c.u(i+1,4),a)},
a4(a,b,c){return J.H(b.h(0,"a"),"bid")?this.co(a,b,c):this.dR(a,b,c)},
co(a,b,c){var s,r,q,p,o,n=this,m=null,l=n.a,k=n.P(a,b)
if(k!=null)return k
s=l.RG.h(0,"bid")
if(s==null)s=0
if(s===0||l.RG.h(0,"hold")!=null)return"wrongPhase"
r=J.au(B.a.gp(l.e)).f.a
q=b.h(0,"s")
p=l.b
if(!(a>=0&&a<p.length))return A.a(p,a)
p[a].Q=0
if(A.a9(q)&&q>=0&&q<4){p=q===r
if(s===1?!p:p)return"badSuit"
n.eD(a,q,c)
return m}p=n.c
B.a.j(p,new A.f("pass",a,-1,0,B.b,m,B.b,B.d))
o=l.RG.h(0,"dealer")
o.toString
if(a!==o)n.F(B.c.u(a+1,4),c)
else{++o
if(s===1){l.RG.k(0,"bid",2)
n.F(B.c.u(o,4),c)}else{B.a.j(p,new A.f("redeal",-1,-1,0,B.b,m,B.b,B.d))
l.RG.k(0,"dealer",B.c.u(o,4))
n.b6(c)}}return m},
eD(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=J.au(B.a.gp(h.e)),f=h.RG.h(0,"dealer")
f.toString
h.saL(A.b([],t.u))
s=h.RG
s.k(0,"tr",b)
s.k(0,"tk",a)
s.k(0,"bid",0)
s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
B.a.j(r.c,g)
r.A("takes")
r=t.Y
q=this.c
B.a.j(q,new A.f("trump",a,-1,b,A.b([g],r),null,B.b,B.d))
for(p=t.S,o=1;o<=4;++o){n=B.c.u(f+o,4)
m=A.b([],r)
l=n===a
k=0
for(;;){if(!(k<(l?2:3)))break
j=h.c
if(0>=j.length)return A.a(j,-1)
B.a.j(m,j.pop());++k}if(!(n<s.length))return A.a(s,n)
B.a.E(s[n].c,m)
B.a.j(q,new A.f("draw",n,-1,m.length,B.b,null,m,A.ae([n],p)))}for(n=0;n<4;++n){if(!(n<s.length))return A.a(s,n)
i=s[n].c
if(B.a.G(i,new A.eo(b))&&B.a.G(i,new A.ep(b)))h.RG.k(0,"_bel",n)}this.bZ(B.c.u(f+1,4),c)},
c_(a,b){var s,r=this.a,q=!1
if(r.RG.h(0,"_bel")===a)if(b.f.a===this.gaY()){q=b.c
q=q===12||q===13}if(q){q=r.RG.h(0,"belN")
s=(q==null?0:q)+1
r.RG.k(0,"belN",s)
q=s===1?"belote":"rebelote"
B.a.j(this.c,new A.f("event",a,-1,0,B.b,q,B.b,B.d))
if(s===2){q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q[a].A("belotes")}}},
d9(a,b,c){var s,r,q,p,o
t.v.a(b)
s=this.a
r=B.c.u(a,2)
q=s.R8
if(!(r<q.length))return A.a(q,r)
p=q[r]
o=B.a.U(b,0,new A.en(this),t.S)
B.a.k(q,r,p+(o+(c?10:0)))
q=s.RG
p="t"+r
o=q.h(0,p)
q.k(0,p,(o==null?0:o)+1)},
cC(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.a,e=f.RG.h(0,"tk")
e.toString
s=B.c.u(e,2)
r=1-s
q=A.m(f.R8,t.S)
p=A.b([0,0],t.t)
for(o=[0,1],n=o.length,m=0;m<n;++m){l=o[m]
if(f.RG.h(0,"t"+l)===8)B.a.k(q,l,252)}k=f.RG.h(0,"_bel")
if(k==null)k=-1
if(k>=0&&f.RG.h(0,"belN")===2)B.a.k(p,B.c.u(k,2),20)
o=q.length
if(!(s<o))return A.a(q,s)
n=q[s]+p[s]
if(!(r<o))return A.a(q,r)
j=n>q[r]+p[r]
o=f.p4
i=o.length
if(j){if(!(s<i))return A.a(o,s)
B.a.k(o,s,o[s]+n)
o=f.p4
if(!(r<o.length))return A.a(o,r)
n=o[r]
if(!(r<q.length))return A.a(q,r)
B.a.k(o,r,n+(q[r]+p[r]))
n=f.b
if(!(e>=0&&e<n.length))return A.a(n,e)
n[e].A("contracts")}else{if(!(r<i))return A.a(o,r)
n=o[r]
i=f.RG.h(0,"t"+s)===0?252:162
B.a.k(o,r,n+(i+p[r]))
i=f.p4
if(!(s<i.length))return A.a(i,s)
B.a.k(i,s,i[s]+p[s])}if(f.RG.h(0,"t"+s)===8){o=f.b
if(!(e>=0&&e<o.length))return A.a(o,e)
o[e].A("capots")}o=j?1:0
B.a.j(g.c,new A.f("dealEnd",e,-1,o,B.b,null,B.b,B.d))
if(B.a.G(f.p4,new A.ek())){o=f.p4
n=o.length
if(0>=n)return A.a(o,0)
i=o[0]
if(1>=n)return A.a(o,1)
o=o[1]
if(i===o)h=s
else h=i>o?0:1
g.aP(new A.el(h,e))
return}e=f.RG
o=e.h(0,"dealer")
o.toString
e.k(0,"dealer",B.c.u(o+1,4))
g.bU(2,2600,a)},
ah(){var s,r,q,p,o,n=this.a,m=n.p4,l=m.length
if(0>=l)return A.a(m,0)
s=m[0]
r=n.R8
q=r.length
if(0>=q)return A.a(r,0)
p=r[0]
if(1>=l)return A.a(m,1)
m=m[1]
if(1>=q)return A.a(r,1)
o=[s+p,m+r[1]]
m=o.length
if(0>=m)return A.a(o,0)
l=o[0]
if(1>=m)return A.a(o,1)
this.aP(new A.em(l>=o[1]?0:1))},
a_(a){var s,r,q,p=this,o=p.a
if(o.RG.h(0,"hold")==null){s=o.RG.h(0,"bid")
s=(s==null?0:s)>0}else s=!1
if(s){r=o.r
s=o.b
if(!(r>=0&&r<s.length))return A.a(s,r)
q=s[r].Q
B.a.j(p.c,new A.f("timeout",r,-1,0,B.b,null,B.b,B.d))
p.co(r,B.L,a)
if(!(r<s.length))return A.a(s,r)
s[r].Q=q+1
return}p.dU(a)}}
A.eo.prototype={
$1(a){t.U.a(a)
return a.f.a===this.a&&a.c===13},
$S:0}
A.ep.prototype={
$1(a){t.U.a(a)
return a.f.a===this.a&&a.c===12},
$S:0}
A.en.prototype={
$2(a,b){return A.d(a)+A.ke(t.U.a(b),this.a.gaY())},
$S:9}
A.ek.prototype={
$1(a){return A.d(a)>=501},
$S:1}
A.el.prototype={
$1(a){var s=B.c.u(a,2)===this.a?0:10
return s+(a===this.b?0:1)},
$S:2}
A.em.prototype={
$1(a){return B.c.u(a,2)===this.a?0:1},
$S:2}
A.c8.prototype={
b8(a,b){t.U.a(a)
A.d(b)
return a.c},
bV(a){var s=this.a,r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
return A.lG(r[a].c,this.gbo(),s.RG.h(0,"hb")===1,s.RG.h(0,"first")===1)},
gcW(){var s=this.a,r=s.b.length,q=s.RG.h(0,"deal")
if(q==null)q=1
if(r===4)return B.bK[B.c.u(q,4)]
return B.bJ[B.c.u(q,3)]},
a1(a,b){var s
t.L.a(a)
s=this.a
s.saS(A.a7(s.b.length,0,!1,t.S))
s.RG.k(0,"deal",0)
this.b6(b)},
b6(a){var s,r,q,p,o,n=this,m=n.a,l=m.b,k=l.length,j=A.j9(m.a)
B.a.al(j,n.b)
m.saA(j)
j=t.Y
m.saH(A.b([],j))
m.sbr(A.a7(k,0,!1,t.S))
for(s=l.length,r=0;r<l.length;l.length===s||(0,A.i)(l),++r)l[r].saB(A.b([],j))
q=m.c
m.saA(A.b([],j))
n.bi(q)
l=m.RG
j=l.h(0,"deal")
l.k(0,"deal",(j==null?0:j)+1)
l.k(0,"hb",0)
l.k(0,"first",1)
l.H(0,"lead")
l.H(0,"hold")
n.bj()
p=n.gcW()
if(p===0)return n.dd(a)
l=A.b([],t.p)
for(j=t.t,o=0;o<k;++o)l.push(A.b([o,B.c.u(o+p+k,k),3],j))
m.sc6(l)
m.Q=B.F
m.CW=a+3e4
B.a.j(n.c,new A.f("passCards",-1,-1,p,B.b,null,B.b,B.d))},
dd(a){var s=B.a.Y(this.a.b,new A.eV())
this.bZ(s<0?0:s,a)},
bS(a,b,c){var s,r,q,p,o=this.a
if(o.Q!==B.F)return"wrongPhase"
s=B.a.Y(o.at,new A.eQ(a))
if(s<0)return"notYourTurn"
r=b.h(0,"c")
q=this.aO(a,typeof r=="string"?A.b([r],t.s):r)
if(q==null)return"notInHand"
if(q.length!==3)return"giveCount"
p=o.b
if(!(a>=0&&a<p.length))return A.a(p,a)
p[a].Q=0
this.cI(s,q,c)
return null},
cI(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.v.a(b)
s=h.a
r=B.a.Z(s.at,a)
q=s.b
p=J.w(r)
o=p.h(r,0)
if(!(o>=0&&o<q.length))return A.a(q,o)
B.a.ak(q[o].c,B.a.gae(b))
B.a.k(s.k4,p.h(r,0),b)
o=A.l(b)
s.ok.E(0,new A.B(b,o.i("c(1)").a(new A.eR()),o.i("B<1,c>")))
o=h.c
B.a.j(o,new A.f("give",p.h(r,0),-1,3,B.b,null,B.b,B.d))
if(s.at.length!==0)return
n=q.length
m=h.gcW()
for(p=t.S,l=0;l<n;++l){k=B.c.u(l+m+n,n)
j=s.k4
if(!(l<j.length))return A.a(j,l)
i=j[l]
if(!(k<q.length))return A.a(q,k)
B.a.E(q[k].c,i)
B.a.j(o,new A.f("tribute",l,k,i.length,B.b,null,i,A.ae([l,k],p)))}s.Q=B.h
h.dd(c)},
bO(a){var s,r=this.a,q=r.b
r=J.z(B.a.gp(r.at),0)
if(!(r>=0&&r<q.length))return A.a(q,r)
s=A.m(q[r].c,t.U)
B.a.R(s,new A.eO())
this.cI(0,A.aE(s,0,A.b7(3,"count",t.S),A.l(s).c).aR(0),a)},
c_(a,b){if(b.f===B.M&&this.a.RG.h(0,"hb")!==1){this.a.RG.k(0,"hb",1)
B.a.j(this.c,new A.f("event",a,-1,0,B.b,"hearts",B.b,B.d))}},
d9(a,b,c){var s,r
t.v.a(b)
s=this.a
r=s.R8
if(!(a>=0&&a<r.length))return A.a(r,a)
B.a.k(r,a,r[a]+B.a.U(b,0,new A.eS(),t.S))
s.RG.k(0,"first",0)
if(B.a.G(b,new A.eT())){r=s.b
if(!(a<r.length))return A.a(r,a)
r[a].A("queens")
B.a.j(this.c,new A.f("event",a,-1,0,B.b,"queen",B.b,B.d))}},
cC(a){var s,r,q,p,o,n=this,m=n.a,l=m.b,k=l.length,j=B.a.V(m.R8,26)
for(s=j<0,r=0;r<k;++r){q=m.p4
if(!(r<q.length))return A.a(q,r)
p=q[r]
if(s){o=m.R8
if(!(r<o.length))return A.a(o,r)
o=o[r]}else o=r===j?0:26
B.a.k(q,r,p+o)}if(j>=0){if(!(j<l.length))return A.a(l,j)
l[j].A("moons")
B.a.j(n.c,new A.f("event",j,-1,0,B.b,"moon",B.b,B.d))}for(r=0;r<k;++r){s=m.R8
if(!(r<s.length))return A.a(s,r)
if(s[r]===0){if(!(r<l.length))return A.a(l,r)
l[r].A("clean")}}B.a.j(n.c,new A.f("dealEnd",-1,-1,j,B.b,null,B.b,B.d))
if(B.a.G(m.p4,new A.eM())){n.aP(new A.eN(m))
return}n.bU(2,2600,a)},
ah(){return this.aP(new A.eP(this))}}
A.eV.prototype={
$1(a){return B.a.G(t.k.a(a).c,new A.eU())},
$S:13}
A.eU.prototype={
$1(a){t.U.a(a)
return a.f===B.ai&&a.c===2},
$S:0}
A.eQ.prototype={
$1(a){return J.z(t.L.a(a),0)===this.a},
$S:5}
A.eR.prototype={
$1(a){return t.U.a(a).a},
$S:3}
A.eO.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
return B.c.K(A.e8(b)*20+b.c,A.e8(a)*20+a.c)},
$S:6}
A.eS.prototype={
$2(a,b){return A.d(a)+A.e8(t.U.a(b))},
$S:9}
A.eT.prototype={
$1(a){t.U.a(a)
return a.f===B.N&&a.c===12},
$S:0}
A.eM.prototype={
$1(a){return A.d(a)>=100},
$S:1}
A.eN.prototype={
$1(a){var s=this.a.p4
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a]},
$S:2}
A.eP.prototype={
$1(a){var s=this.a.a,r=s.p4
if(!(a>=0&&a<r.length))return A.a(r,a)
r=r[a]
s=s.R8
if(!(a<s.length))return A.a(s,a)
return r+s[a]},
$S:2}
A.dG.prototype={
a1(a,b){var s,r,q,p,o,n=this
t.L.a(a)
s=n.a
r=s.b
q=r.length
n.bi(s.c)
if(s.a.fx&&a.length===q){r=B.a.gp(a)
p=B.a.gD(a)
o=q>=4
n.df(r,p,o?2:1)
if(o){r=a.length
if(1>=r)return A.a(a,1)
p=a[1]
o=q-2
if(!(o<r))return A.a(a,o)
n.df(p,a[o],1)}s.r=B.a.gD(a)
s.Q=B.F
s.CW=b+25e3
return}r=B.a.Y(r,new A.hM())
s.r=r
n.F(r,b)},
df(a,b,c){var s,r,q,p=this.a,o=p.b
if(!(b>=0&&b<o.length))return A.a(o,b)
s=o[b].c
B.a.R(s,new A.hN(this))
r=B.a.dQ(s,s.length-c)
q=s.length
B.a.fe(s,q-c,q)
if(!(a>=0&&a<o.length))return A.a(o,a)
B.a.E(o[a].c,r)
B.a.j(p.at,A.b([a,b,c],t.t))
B.a.j(this.c,new A.f("tribute",b,a,c,B.b,null,r,A.ae([b,a],t.S)))},
bS(a,b,c){var s,r,q,p,o,n=this.a
if(n.Q!==B.F)return"wrongPhase"
s=B.a.Y(n.at,new A.hJ(a))
if(s<0)return"notYourTurn"
r=b.h(0,"c")
q=this.aO(a,typeof r=="string"?A.b([r],t.s):r)
if(q==null)return"notInHand"
p=q.length
o=n.at
if(!(s<o.length))return A.a(o,s)
if(p!==J.z(o[s],2))return"giveCount"
this.d6(s,q,c)
return null},
d6(a,b,c){var s,r,q,p,o
t.v.a(b)
s=this.a
r=B.a.Z(s.at,a)
q=s.b
p=J.w(r)
o=p.h(r,0)
if(!(o>=0&&o<q.length))return A.a(q,o)
B.a.ak(q[o].c,B.a.gae(b))
o=p.h(r,1)
if(!(o>=0&&o<q.length))return A.a(q,o)
B.a.E(q[o].c,b)
B.a.j(this.c,new A.f("tribute",p.h(r,0),p.h(r,1),b.length,B.b,null,b,A.ae([p.h(r,0),p.h(r,1)],t.S)))
if(s.at.length===0)this.F(s.r,c)},
bO(a){var s,r,q,p=this.a,o=B.a.gp(p.at)
p=p.b
s=J.w(o)
r=s.h(o,0)
if(!(r>=0&&r<p.length))return A.a(p,r)
q=A.m(p[r].c,t.U)
B.a.R(q,new A.hI(this))
this.d6(0,A.aE(q,0,A.b7(s.h(o,2),"count",t.S),A.l(q).c).aR(0),a)},
aw(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.P(a,b)
if(g!=null)return g
s=h.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=h.aO(a,b.h(0,"c"))
if(p==null)return"notInHand"
o=A.c_(s.a8(),p)
if(o!=null)return o
n=B.a.gp(p).c
r=s.a8().am(n)
m=s.e
l=m.length!==0&&J.au(B.a.gD(m)).c===n
h.bK(a,p)
B.a.j(s.e,p)
s.x=a
m=s.a
if(!m.ay)s.sar(A.E(t.S))
k=h.c
B.a.j(k,new A.f("play",a,-1,p.length,p,null,B.b,B.d))
if(p.length===4&&m.p2.q(0,B.a6)){s.cy=s.ay<s.cy?0:1073741824
q.A("revolutions")
B.a.j(k,new A.f("event",a,-1,0,B.b,"revolution",B.b,B.d))}if(q.c.length===0){if(n===2&&m.p2.q(0,B.V))h.bP(a,"two")
else h.ad(a)
if(h.aX())return null}for(k=s.e,j=A.l(k).i("bp<1>"),j=new A.bp(k,j).dS(0,j.i("j(P.E)").a(new A.hK(n))),j=new A.bq(J.C(j.a),j.b,j.$ti.i("bq<1>")),i=0;j.m();)i+=J.M(j.gn())
if(!(r===15&&m.p2.q(0,B.a7)))r=i===4&&p.length<4
else r=!0
if(r)h.bc(c)
else h.cT(c,l&&m.p2.q(0,B.a8))
return null},
bc(a){var s,r,q=this,p=q.a,o=p.x
q.bI()
s=p.b
if(!(o>=0&&o<s.length))return A.a(s,o)
s=s[o]
r=s.d===0&&s.e===0?o:q.M(o)
B.a.j(q.c,new A.f("pileWon",o,r,0,B.b,null,B.b,B.d))
q.F(r,a)},
cT(a,b){var s,r,q,p,o=this,n=o.a,m=A.b([],t.t)
for(s=o.aQ(o.M(n.r)),r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q){p=s[q]
if(p!==n.x&&!n.y.q(0,p))m.push(p)}if(b&&m.length!==0)B.a.j(o.c,new A.f("blocked",n.r,B.a.Z(m,0),0,B.b,null,B.b,B.d))
if(m.length===0)o.bc(a)
else o.F(B.a.gp(m),a)},
el(a){return this.cT(a,!1)},
ao(a,b,c){var s,r,q=this,p=q.P(a,b)
if(p!=null)return p
s=q.a
if(s.e.length===0)return"mustLead"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
s.y.j(0,a)
B.a.j(q.c,new A.f("pass",a,-1,0,B.b,null,B.b,B.d))
q.el(c)
return null},
aE(a,b,c){return"drawDisabled"},
a_(a){var s,r,q,p=this,o=p.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(p.c,new A.f("timeout",n,-1,0,B.b,null,B.b,B.d))
if(p.ao(n,B.L,a)!=null){r=o.a8()
if(!(n<m.length))return A.a(m,n)
q=t.z
p.aw(n,A.q(["c",A.b([B.a.ag(m[n].c,new A.hO(r)).gJ()],t.s)],q,q),a)}if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1}}
A.hM.prototype={
$1(a){return B.a.G(t.k.a(a).c,new A.hL())},
$S:13}
A.hL.prototype={
$1(a){t.U.a(a)
return a.f===B.M&&a.c===12},
$S:0}
A.hN.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=a.c
if(r===2)r=15
s=b.c
return B.c.K(r,s===2?15:s)},
$S:6}
A.hJ.prototype={
$1(a){return J.z(t.L.a(a),0)===this.a},
$S:5}
A.hI.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=a.c
if(r===2)r=15
s=b.c
return B.c.K(r,s===2?15:s)},
$S:6}
A.hK.prototype={
$1(a){return J.au(t.v.a(a)).c===this.a},
$S:7}
A.hO.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return s.am(b.c)<s.am(a.c)?b:a},
$S:10}
A.dI.prototype={
a1(a,b){var s,r,q,p,o
t.L.a(a)
s=this.a
r=A.b([],t.p)
for(q=t.S,p=0;p<6;++p)r.push(A.a7(7,0,!1,q))
s.saC(r)
o=a.length===2?B.a.gD(a):this.b.B(2)
s.RG.k(0,"st",o)
this.F(o,b)},
a4(a,b,c){var s,r,q=this.P(a,b)
if(q!=null)return q
if(!J.H(b.h(0,"a"),"drop"))return"unknownAction"
s=b.h(0,"k")
if(!A.a9(s))return"badTarget"
r=this.a
if(A.c1(r.p2,s)<0)return"columnFull"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
this.cB(a,s,c)
return null},
cB(a,b,c){var s,r,q,p,o,n=this,m=n.a,l=A.c1(m.p2,b),k=m.p2
if(!(l>=0&&l<k.length))return A.a(k,l)
J.ah(k[l],b,a+1)
m.x=a
k=m.b
if(!(a>=0&&a<k.length))return A.a(k,a)
k[a].A("played")
s=n.c
B.a.j(s,new A.f("drop",a,l,b,B.b,null,B.b,B.d))
r=A.kp(m.p2,l,b)
if(r.length!==0){for(q=0;q<r.length;++q){p=m.RG
o=r[q]
p.k(0,"ln"+q,o.a*7+o.b)}if(!(a<k.length))return A.a(k,a)
k[a].A("fours")
B.a.j(s,new A.f("line",a,-1,r.length,B.b,null,B.b,B.d))
n.a0(a)
return}if(J.kw(B.a.gp(m.p2),new A.hP())){B.a.j(s,new A.f("event",-1,-1,0,B.b,"full",B.b,B.d))
k=m.RG.h(0,"st")
n.a0(1-(k==null?0:k))
return}n.F(1-a,c)},
a0(a){this.ad(a)
this.ad(1-a)
this.b4()},
ah(){var s=this.a.RG.h(0,"st")
return this.a0(1-(s==null?0:s))},
a_(a){var s,r,q,p,o=this.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(this.c,new A.f("timeout",n,-1,0,B.b,null,B.b,B.d))
r=A.b([],t.t)
for(q=0;q<7;++q){p=B.ag[q]
if(A.c1(o.p2,p)>=0)r.push(p)}this.cB(n,B.a.gp(r),a)
if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1},
aE(a,b,c){return"drawDisabled"},
ao(a,b,c){return"cannotPass"}}
A.hP.prototype={
$1(a){return A.d(a)!==0},
$S:1}
A.ct.prototype={
a1(a,b){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=l.a
for(r=s.b,q=0;q<13;++q)for(p=r.length,o=0;o<r.length;r.length===p||(0,A.i)(r),++o){n=r[o].c
m=s.c
if(0>=m.length)return A.a(m,-1)
B.a.j(n,m.pop())}p=s.c
if(0>=p.length)return A.a(p,-1)
s.saH(A.b([p.pop()],t.Y))
B.a.j(l.c,new A.f("deal",-1,-1,13,B.b,null,B.b,B.d))
l.a6(l.b.B(r.length),b)},
a6(a,b){var s=this.a,r=s.RG
r.H(0,"dr")
r.H(0,"tk")
this.F(a,b)
s.CW=b+s.a.d*1000},
ed(){var s,r,q=this.a
if(q.c.length===0){s=q.d
if(s.length<2)return null
r=s.pop()
s=q.d
B.a.al(s,this.b)
q.saA(s)
q.saH(A.b([r],t.Y))
B.a.j(this.c,new A.f("reshuffle",-1,-1,q.c.length,B.b,null,B.b,B.d))}s=q.c
if(0>=s.length)return A.a(s,-1)
return s.pop()},
a4(a,b,c){var s,r=this,q=r.P(a,b)
if(q!=null)return q
switch(b.h(0,"a")){case"draw":s=r.c1(a,!1,c)
break
case"take":s=r.c1(a,!0,c)
break
case"meld":s=r.ek(a,b.h(0,"m"),c)
break
case"add":s=r.e9(a,b.h(0,"k"),b.h(0,"c"),c)
break
case"play":s=r.cw(a,b.h(0,"c"),c)
break
default:s="unknownAction"
break}return s},
c1(a,b,c){var s,r,q,p=null,o=this.a
if(o.RG.h(0,"dr")===1)return"alreadyDrew"
if(b){s=o.d
r=s.length
if(r===0)q=p
else{if(0>=r)return A.a(s,-1)
s=s.pop()
q=s}}else q=this.ed()
if(q==null)return"emptyDraw"
s=o.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
B.a.j(s.c,q)
s.Q=0
s.A("drawn")
s=q.a
r=t.S
o.saI(A.ae([s],r))
o.RG.k(0,"dr",1)
if(b)o.RG.k(0,"tk",s)
s=t.Y
s=b?new A.f("pickDiscard",a,-1,0,A.b([q],s),p,B.b,B.d):new A.f("draw",a,-1,1,B.b,p,A.b([q],s),A.ae([a],r))
B.a.j(this.c,s)
return p},
ek(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=h.b
if(!(a>=0&&a<g.length))return A.a(g,a)
s=g[a]
if(h.RG.h(0,"dr")!==1)return"mustDraw"
if(t.j.b(b)){g=J.w(b)
g=g.gC(b)||g.gl(b)>6}else g=!0
if(g)return"badMeld"
r=A.b([],t.u)
g=t.S
q=A.E(g)
for(p=J.C(b);p.m();){o=i.cY(a,p.gn())
if(o==null||B.a.G(o,new A.hR(q)))return"notInHand"
n=A.bZ(o)
if(n==null)return"badMeld"
B.a.j(r,n)}p="o"+a
if(h.RG.h(0,p)!==1&&B.a.U(r,0,new A.hS(),g)<51)return"openTooLow"
m=h.RG.h(0,p)!==1
B.a.ak(s.c,new A.hT(q))
l=s.Q=0
s.aF("melds",r.length)
B.a.E(h.e,r)
h.RG.k(0,p,1)
g=r.length
p=m?"open":null
k=A.b([],t.Y)
for(j=r.length;l<r.length;r.length===j||(0,A.i)(r),++l)B.a.E(k,r[l])
B.a.j(i.c,new A.f("meld",a,-1,g,k,p,B.b,B.d))
i.cP(a,c,m)
return null},
e9(a,b,c,d){var s,r,q,p=this,o=p.a,n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
s=n[a]
if(o.RG.h(0,"dr")!==1)return"mustDraw"
if(o.RG.h(0,"o"+a)!==1)return"notOpened"
if(!A.a9(b)||b<0||b>=o.e.length)return"badTarget"
r=p.cY(a,c)
if(r==null)return"notInHand"
n=o.e
if(b>>>0!==b||b>=n.length)return A.a(n,b)
n=A.m(n[b],t.U)
B.a.E(n,r)
q=A.bZ(n)
if(q==null)return"badMeld"
B.a.ak(s.c,B.a.gae(r))
s.Q=0
s.aF("layoffs",r.length)
B.a.k(o.e,b,q)
B.a.j(p.c,new A.f("layoff",a,b,r.length,r,null,B.b,B.d))
p.cO(a,d)
return null},
cw(a,b,c){var s,r,q,p=this,o=p.a,n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
s=n[a]
if(o.RG.h(0,"dr")!==1)return"mustDraw"
r=p.aO(a,b)
if(r==null||r.length!==1)return"notInHand"
q=B.a.gp(r)
if(q.a===o.RG.h(0,"tk")&&s.c.length>1)return"sameCard"
B.a.H(s.c,q)
s.Q=0
s.A("played")
B.a.j(o.d,q)
B.a.j(p.c,new A.f("play",a,-1,1,A.b([q],t.Y),null,B.b,B.d))
if(p.cO(a,c))return null
p.a6(B.c.u(a+1,n.length),c)
return null},
cY(a,b){var s,r,q,p
if(t.j.b(b)){s=J.w(b)
s=s.gC(b)||s.gl(b)>14||s.au(b).a!==s.gl(b)}else s=!0
if(s)return null
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a].c
q=A.b([],t.Y)
for(s=J.C(b);s.m();){p=B.a.Y(r,new A.hV(s.gn()))
if(p<0)return null
if(!(p<r.length))return A.a(r,p)
B.a.j(q,r[p])}return q},
c0(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.U(s[a].c,0,new A.hU(),t.S)},
cP(a,b,c){var s,r,q=this,p=q.a,o=p.b
if(!(a>=0&&a<o.length))return A.a(o,a)
s=o[a]
if(s.c.length!==0)return!1
s.A("outs")
if(c){if(!(a<o.length))return A.a(o,a)
o[a].A("ramis")
B.a.j(q.c,new A.f("event",a,-1,0,B.b,"rami",B.b,B.d))}s=A.b([],t.t)
for(r=0;r<o.length;++r)s.push(q.c0(r))
p.saS(s)
q.aP(new A.hQ(a,p))
return!0},
cO(a,b){return this.cP(a,b,!1)},
ah(){var s,r,q=this,p=q.a,o=A.b([],t.t)
for(s=p.b,r=0;r<s.length;++r)o.push(q.c0(r))
p.saS(o)
q.aP(q.gen())},
a_(a){var s,r,q,p,o,n,m=this,l=m.a,k=l.r,j=l.b
if(!(k>=0&&k<j.length))return A.a(j,k)
s=j[k]
j=s.Q
B.a.j(m.c,new A.f("timeout",k,-1,0,B.b,null,B.b,B.d))
if(l.RG.h(0,"dr")!==1)m.c1(k,!1,a)
r=s.c
q=A.l(r)
p=q.i("n<1>")
o=A.m(new A.n(r,q.i("j(1)").a(new A.hW(l)),p),p.i("e.E"))
n=o.length===0?s.c:o
m.cw(k,A.b([B.a.ag(n,new A.hX()).gJ()],t.s),a)
s.Q=j+1}}
A.hR.prototype={
$1(a){return!this.a.j(0,t.U.a(a).a)},
$S:0}
A.hS.prototype={
$2(a,b){return A.d(a)+A.jx(t.v.a(b))},
$S:24}
A.hT.prototype={
$1(a){return this.a.q(0,t.U.a(a).a)},
$S:0}
A.hV.prototype={
$1(a){return t.U.a(a).gJ()===this.a},
$S:0}
A.hU.prototype={
$2(a,b){A.d(a)
t.U.a(b)
return a+(b.f!=null&&b.c===0?25:A.ec(b.c))},
$S:9}
A.hQ.prototype={
$1(a){var s
if(a===this.a)s=-1
else{s=this.b.p4
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}return s},
$S:2}
A.hW.prototype={
$1(a){var s
t.U.a(a)
if(a.a!==this.a.RG.h(0,"tk"))s=!(a.f!=null&&a.c===0)
else s=!1
return s},
$S:0}
A.hX.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=b.f!=null&&b.c===0?25:A.ec(b.c)
return s>(a.f!=null&&a.c===0?25:A.ec(a.c))?b:a},
$S:10}
A.cA.prototype={
ad(a){var s
A.d(a)
s=this.a
B.a.j(s.fx,a)
this.d0(a,s.fx.length)},
bP(a,b){var s=this.a
B.a.j(s.fy,a)
B.a.j(this.c,new A.f("fall",a,-1,0,B.b,b,B.b,B.d))
this.d0(a,s.b.length-s.fy.length+1)},
d0(a,b){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s.d=b
s.y=0
B.a.j(this.c,new A.f("finish",a,-1,b,B.b,null,B.b,B.d))},
aX(){var s=this.a.gT(),r=A.m(s,s.$ti.i("e.E"))
s=r.length
if(s>1)return!1
if(s===1)this.ad(B.a.gp(r))
this.b4()
return!0},
b4(){var s=this.a,r=t.S,q=A.m(s.fx,r),p=s.fy
B.a.E(q,new A.bp(p,A.l(p).i("bp<1>")))
s.sbv(q)
s.k1=s.id=0
s.sbg(A.E(r))
this.bL()},
bn(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a].c
return s.length*1000+B.a.U(s,0,new A.it(),t.S)},
ah(){var s=this,r=s.aQ(s.a.r),q=A.m(r,t.S)
B.a.R(q,new A.iq(s,r))
B.a.a2(q,s.gdl())
s.b4()},
aP(a){var s,r,q
t.dF.a(a)
s=this.a.b.length
r=J.jX(s,t.S)
for(q=0;q<s;++q)r[q]=q
B.a.R(r,new A.is(a))
B.a.a2(r,this.gdl())
this.b4()},
bi(a){var s,r,q,p,o,n
t.v.a(a)
s=this.a.b
r=s.length
q=B.j.eN(a.length/r)
p=this.b.B(r)
for(o=0;a.length!==0;++o){n=B.c.u(p+o,r)
if(!(n<s.length))return A.a(s,n)
B.a.j(s[n].c,B.a.fd(a))}B.a.j(this.c,new A.f("deal",-1,-1,q,B.b,null,B.b,B.d))},
aO(a,b){var s,r,q,p,o,n
if(t.j.b(b)){s=J.w(b)
s=s.gC(b)||s.gl(b)>8||s.au(b).a!==s.gl(b)}else s=!0
if(s)return null
r=A.b([],t.Y)
for(s=J.C(b),q=this.a.b;s.m();){p=s.gn()
if(!(a>=0&&a<q.length))return A.a(q,a)
o=B.a.Y(q[a].c,new A.ir(p))
if(o<0)return null
if(!(a<q.length))return A.a(q,a)
n=q[a].c
if(!(o<n.length))return A.a(n,o)
B.a.j(r,n[o])}return r},
bK(a,b){var s,r
t.v.a(b)
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
B.a.ak(r.c,B.a.gae(b))
r.Q=0
r.aF("played",b.length)
if(b.length>1){if(!(a<s.length))return A.a(s,a)
s[a].A("combos")}if(b.length===4){if(!(a<s.length))return A.a(s,a)
s[a].A("quads")}}}
A.it.prototype={
$2(a,b){return A.d(a)+t.U.a(b).gbz()},
$S:9}
A.iq.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=B.c.K(s.bn(a),s.bn(b))
if(r!==0)s=r
else{s=this.b
s=B.c.K(B.a.V(s,a),B.a.V(s,b))}return s},
$S:4}
A.is.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=J.aG(s.$1(a),s.$1(b))
return r!==0?r:B.c.K(a,b)},
$S:4}
A.ir.prototype={
$1(a){return t.U.a(a).gJ()===this.a},
$S:0}
A.fK.prototype={
dV(a,b){var s,r=this,q=new A.fL(),p=new A.fO(b),o=J.w(a),n=t.f
if(o.h(a,6)!=null)q=A.n7(n.a(o.h(a,6)),q,A.v(o.h(a,0)),p)
else{s=A.v(o.h(a,0))
p=A.l2(q,A.v(o.h(a,1)),A.dL(n.a(o.h(a,2))),12e3,s,A.a1(o.h(a,3)),A.a1(o.h(a,4)),null,15e3,p)
q=p}r.a!==$&&A.p3()
r.a=q
if(A.a1(o.h(a,5)))q.sf9(new A.fM(r,b))
A.na(B.bf,new A.fN(r))},
f0(a){var s,r=J.w(a)
switch(r.h(a,0)){case"r":s=this.a
s===$&&A.ef()
s.fc(A.v(r.h(a,1)),t.f.a(r.h(a,2)))
break
case"c":s=this.a
s===$&&A.ef()
s.ce(A.v(r.h(a,1)),A.a1(r.h(a,2)))
break
case"a":r=this.a
r===$&&A.ef()
r.a5()
r.cZ()
break}}}
A.fL.prototype={
$0(){return Date.now()},
$S:46}
A.fO.prototype={
$3(a,b,c){return this.a.$1(["s",a,b,t.d1.a(c)])},
$S:47}
A.fM.prototype={
$0(){var s=this.a.a
s===$&&A.ef()
return this.b.$1(["p",s.dM()])},
$S:14}
A.fN.prototype={
$1(a){var s=this.a.a
s===$&&A.ef()
return s.fj()},
$S:48}
A.dJ.prototype={}
A.b2.prototype={
ac(){return"RoomStatus."+this.b}}
A.as.prototype={
a3(){var s=this
return A.q(["id",s.a,"n",s.b,"bot",s.c,"av",s.d,"fr",s.e,"ti",s.f,"bk",s.r,"lv",s.w,"rt",s.x,"gm",s.y,"on",s.z,"sp",s.Q,"lf",s.as,"au",s.ax,"rd",s.at,"aw",s.ay],t.N,t.z)},
seJ(a){this.d=A.v(a)},
seZ(a){this.e=A.v(a)},
sfk(a){this.f=A.v(a)},
seK(a){this.r=A.v(a)},
sf7(a){this.ch=A.d(a)}}
A.hY.prototype={
gav(){var s=this.Q,r=A.l(s)
return new A.n(s,r.i("j(1)").a(new A.i9()),r.i("n<1>"))},
aq(a){var s,r,q,p
for(s=this.Q,r=s.length,q=0;q<r;++q){p=s[q]
if(p.a===a)return p}return null},
fc(a,b){var s,r,q,p,o=this,n=b.h(0,"id")
if(typeof n=="string"){r=o.fr
q=r.h(0,a)
if(q==null){q=A.b([],t.s)
r.k(0,a,q)}if(B.a.q(q,n))return
B.a.j(q,n)
if(q.length>64)B.a.Z(q,0)}s=null
try{s=o.ef(a,b)}catch(p){s="malformed"}if(s!=null)o.d.$3(a,"err",A.q(["id",n,"code",s,"at",++o.cx],t.N,t.z))},
ef(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e="badTarget",d=b.h(0,"t"),c=J.b8(d)
if(c.a9(d,"hello"))return g.eg(a,b)
s=g.aq(a)
if(s==null||s.as)return"notMember"
r=a===g.a
if(s.ax&&c.a9(d,"act"))s.ax=!1
if("act"===d)return g.ey(a,t.f.a(b.h(0,"a")))
if("sync"===d){g.ce(a,!0)
g.bl(a)
return f}if("chat"===d)return g.ez(s,A.v(b.h(0,"m")))
if("quick"===d)return g.d8(s,f,A.v(b.h(0,"k")))
if("emote"===d){if(!g.cN(a))return"slowDown"
c=g.dx
B.a.j(c,[++g.dy,a,B.e.ab(A.x(b.h(0,"e")),0,Math.min(12,A.x(b.h(0,"e")).length))])
if(c.length>6)B.a.Z(c,0)
g.b3("emote",A.q(["l",c],t.N,t.z))
return f}if("away"===d){s.ay=J.H(b.h(0,"v"),!0)
g.a5()
return f}if("ready"===d){s.at=!0
g.a5()
if(g.as===B.l){c=g.gav()
q=c.$ti
q=new A.n(c,q.i("j(e.E)").a(new A.i2()),q.i("n<e.E>")).X(0,new A.i3())
c=q}else c=!1
if(c){c=g.id
q=g.e.$0()
if(typeof q!=="number")return q.fp()
g.id=Math.min(c,q+600)}return f}if("leave"===d){g.cM(s)
return f}p="cfg"===d
if(p&&r){if(g.as===B.l)return"inGame"
o=A.dL(t.f.a(b.h(0,"cfg")))
n=o.cc()
if(n.length!==0)return"config."+B.a.gp(n)
if(g.gav().gl(0)>o.b)return"config.tooManyPlayers"
g.c=o
g.a5()
return f}m="bot"===d
if(m&&r)return g.cl(A.e6(b.h(0,"lv")))
l="kick"===d
if(l&&r){k=g.aq(A.x(b.h(0,"who")))
if(k==null||k.a===g.a)return e
if(!k.c)g.ch.j(0,k.a)
g.d.$3(k.a,"bye",A.q(["why","kicked"],t.N,t.z))
g.cM(k)
return f}j="host"===d
if(j&&r){k=g.aq(A.x(b.h(0,"who")))
if(k==null||k.c||!k.z||k.as)return e
g.a=k.a
g.a5()
return f}i="start"===d
if(i&&r)return g.dN()
h="lobby"===d
if(h&&r){if(g.as!==B.S)return"inGame"
g.dh()
return f}c=!0
if(!p)if(!m)if(!l)if(!j)if(!i)c=h
if(c)return"hostOnly"
return"unknownAction"},
eg(a,b){var s,r,q,p,o,n=this
if(n.ch.q(0,a))return"banned"
if(!J.H(b.h(0,"v"),4))return"version"
s=n.aq(a)
r=s!=null
if(!r||s.as){if(!(r&&n.as===B.l&&n.at.a.V(0,a)>=0)){if(r)B.a.H(n.Q,s)
q=n.as===B.l||n.gav().gl(0)>=n.c.b
if(q&&!n.c.p1)return n.as===B.l?"inGame":"full"
if(q){r=n.Q
p=A.l(r)
p=new A.n(r,p.i("j(1)").a(new A.i4()),p.i("n<1>")).gl(0)>=8
r=p}else r=!1
if(r)return"full"
s=new A.as(a,"Joueur",!1)
s.Q=q
B.a.j(n.Q,s)}s.as=!1}r=b.h(0,"n")
o=B.e.dF(A.x(r==null?"":r))
r=new A.i5()
p=o.length
s.b=p===0?"Joueur":B.e.ab(o,0,Math.min(16,p))
s.seJ(r.$2(b.h(0,"av"),"fox"))
s.seZ(r.$2(b.h(0,"fr"),"plain"))
s.sfk(r.$2(b.h(0,"ti"),"rookie"))
s.seK(r.$2(b.h(0,"bk"),"classic"))
r=A.ai(b.h(0,"lv"))
s.w=B.c.c5(r==null?1:r,1,999)
r=A.ai(b.h(0,"rt"))
s.x=B.c.c5(r==null?1000:r,0,5000)
r=A.ai(b.h(0,"gm"))
s.y=B.c.c5(r==null?0:r,0,1e5)
s.z=!0
s.ax=!1
n.a5()
n.bl(a)
return null},
cl(a){var s,r,q,p,o,n,m,l,k=this
if(!k.c.k4)return"botsDisabled"
if(k.as===B.l)return"inGame"
if(k.gav().gl(0)>=k.c.b)return"full"
s=k.Q
r=A.l(s)
q=r.i("p(1)")
r=r.i("B<1,p>")
p=t.bB
o=t.cc
n=o.i("e.E")
m=A.m(new A.n(B.bO,p.a(new A.hZ(new A.B(s,q.a(new A.i_()),r).au(0))),o),n)
l=A.m(new A.n(B.aD,p.a(new A.i0(new A.B(s,q.a(new A.i1()),r).au(0))),o),n)
r=++k.k1
q=k.f
p=q.B(m.length)
if(!(p>=0&&p<m.length))return A.a(m,p)
p=new A.as("bot-"+r,m[p],!0)
r=l.length
o=r===0
n=o?B.aD:l
r=q.B(o?11:r)
if(!(r>=0&&r<n.length))return A.a(n,r)
p.d=n[r]
p.w=1+q.B(40)
p.at=!0
B.a.j(s,p)
k.a5()
return null},
dN(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.as
if(h===B.l)return"inGame"
if(h===B.S)i.dh()
s=i.gav().gl(0)
h=i.c
r=h.a===B.a5||h.id||s<h.gca()?h.b:s
if(s<r&&h.k4){while(i.gav().gl(0)<r){q=i.cl(null)
if(q!=null)return q}s=i.gav().gl(0)}h=i.c
if(s<h.gca())return"needPlayers"
p=h.dr(s).cc()
if(p.length!==0)return"config."+B.a.gp(p)
o=i.e.$0()
h=i.c
n=A.b([],t.s)
for(m=i.gav(),l=J.C(m.a),m=new A.a4(l,m.b,m.$ti.i("a4<1>"));m.m();)n.push(l.gn().a)
i.at=A.mF(h,n,i.f,o)
for(h=i.Q,n=h.length,k=0;k<n;++k){j=h[k]
j.at=j.c}i.as=B.l
i.ax=i.b+"-"+A.x(o)
i.ay=o
B.a.aG(i.CW)
i.fy.aG(0)
B.a.aG(i.go)
i.a5()
i.aV()
return null},
dh(){var s,r,q,p,o=this
o.as=B.aj
o.at=null
s=o.Q
B.a.ak(s,new A.i8())
for(r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q){p=s[q]
p.at=p.c
p.ax=!1
if(p.Q&&o.gav().gl(0)<o.c.b)p.Q=!1}o.a5()},
ey(a,b){var s,r=this,q=r.at
if(q==null||r.as!==B.l)return"noGame"
if(q.a.V(0,a)<0)return"spectator"
s=q.aZ(a,b,r.e.$0())
if(s==null)r.aV()
return s},
cM(a){var s,r,q,p=this
if(p.as===B.l&&!a.Q){a.as=!0
a.z=!1
a.ax=!0}else B.a.H(p.Q,a)
if(a.a===p.a){s=p.Q
r=A.l(s)
q=A.dk(new A.n(s,r.i("j(1)").a(new A.i6()),r.i("n<1>")),t.G)
if(q!=null)p.a=q.a}p.a5()},
ce(a,b){var s=this,r=s.aq(a)
if(r==null||r.c||r.as||r.z===b)return
r.z=b
if(b){r.ax=!1
s.bl(a)}else r.sf7(s.e.$0())
s.a5()},
cN(a){var s=this.e.$0(),r=this.fx,q=r.h(0,a)
if(q==null){q=A.b([],t.t)
r.k(0,a,q)}B.a.ak(q,new A.i7(s))
if(q.length>=5)return!1
B.a.j(q,s)
return!0},
d8(a,b,c){var s,r,q,p,o,n,m=this,l=a.a
if(!m.cN(l))return"slowDown"
s=b==null?"":b
r=A.l1("[\\x00-\\x1f]",!0,!1)
q=B.e.dF(A.p0(s,r," "))
s=c==null
if(s&&q.length===0)return"empty"
if(q.length>160)q=B.e.ab(q,0,160)
r=m.cy
p=t.N
o=t.z
n=A.D(p,o)
n.k(0,"s",++m.db)
n.k(0,"f",l)
n.k(0,"n",a.b)
if(!s)n.k(0,"k",B.e.ab(c,0,Math.min(12,c.length)))
else n.k(0,"m",A.oQ(q))
B.a.j(r,n)
if(r.length>40)B.a.Z(r,0)
m.b3("chat",A.q(["l",r],p,o))
return null},
ez(a,b){return this.d8(a,b,null)},
fj(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.e.$0(),b=d.at
if(d.as!==B.l||b==null)return
for(s=d.Q,r=s.length,q=d.x,p=0;o=s.length,p<o;s.length===r||(0,A.i)(s),++p){n=s[p]
if(!n.c&&!n.z&&!n.ax&&!n.Q&&c-n.ch>=q){n.ax=!0
d.b3("lobby",d.c9())
o=d.z
if(o!=null)o.$0()}}m=b.a
if(m.Q===B.J){if(c>=d.id){for(p=0;p<o;++p){n=s[p]
n.at=n.c}b.ci(c)
d.a5()
d.aV()}return}if(b.dE(c)){for(s=m.b,r=s.length,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){l=s[p]
n=d.aq(l.a)
if(n!=null&&!n.c&&!n.ax&&l.Q>=2){n.ax=!0
d.b3("lobby",d.c9())
q=d.z
if(q!=null)q.$0()}}d.aV()
return}for(s=d.go,r=s.length,k=0;k<r;++k){j=s[k]
i=j.b
h=j.c
if(c<j.a)continue
B.a.Z(s,k)
if(b.aZ(i,h,c)==null)d.aV()
return}for(s=b.gbp(),s=s.gv(s),r=m.b;s.m();){q=s.gn()
if(q>>>0!==q||q>=r.length)return A.a(r,q)
q=r[q].a
n=d.aq(q)
if(n!=null)o=!(n.c||n.ax)
else o=!0
if(o)continue
g=q+"/"+m.ch
s=n.c?d.c.ok:B.ao
f=new A.d7(s,d.f)
s=d.fy
e=s.h(0,g)
if(e==null){s.aG(0)
s.k(0,g,c+f.fi(A.jV(m.by(q,c))))
return}if(c<e)return
h=f.eQ(A.jV(m.by(q,c)))
if(h==null||b.aZ(q,h,c)!=null){m.CW=c
b.dE(c)}d.aV()
return}},
aV(){var s,r,q,p,o,n,m=this,l=m.at
l.toString
s=m.e.$0()
for(r=l.cb(),q=r.length,p=m.CW,o=0;o<r.length;r.length===q||(0,A.i)(r),++o){n=r[o]
B.a.j(p,new A.a5(++m.cx,n))
if(n.a==="lastCard")m.eF(n.b,s)}while(p.length>40)B.a.Z(p,0)
l=l.a.Q
if(l===B.J)m.id=s+m.y
if(l===B.G)m.as=B.S
m.cZ()
if(m.as===B.S){B.a.aG(m.go)
m.a5()}l=m.z
if(l!=null)l.$0()},
eF(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.at.a.b
if(!(a>=0&&a<g.length))return A.a(g,a)
s=h.aq(g[a].a)
r=h.c.fr
if(s!=null)q=(s.c||s.ax)&&h.f.B(100)<60
else q=!1
if(q)B.a.j(h.go,new A.bU(b+B.j.aM(r*(0.35+h.f.af()*0.5)),s.a,A.q(["a","call"],t.N,t.z)))
for(q=g.length,p=h.f,o=0;o<g.length;g.length===q||(0,A.i)(g),++o){n=g[o]
m=n.a
l=h.aq(m)
if(!(a<g.length))return A.a(g,a)
k=g[a]
if(m===k.a||l==null||!l.c)continue
j=h.c
if(j.id&&n.b===k.b)continue
k=p.B(100)
i=[12,35,60,75]
j=j.ok.a
if(!(j<i.length))return A.a(i,j)
if(k>=i[j])continue
B.a.j(h.go,new A.bU(b+B.j.aM(r*(0.45+p.af()*0.5)),m,A.q(["a","report","g",a],t.N,t.z)))
break}},
bl(a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a4.at,a6=a4.e.$0()
for(s=a4.Q,r=s.length,q=a4.d,p=a4.CW,o=t.J,n=t.N,m=t.z,l=t.eG,k=a7!=null,j=a4.cy,i=0;i<s.length;s.length===r||(0,A.i)(s),++i){h=s[i]
g=!0
if(!h.c)if(!h.as)if(h.z)g=k&&h.a!==a7
if(g)continue
if(k&&j.length!==0)q.$3(h.a,"chat",A.q(["l",j],n,m))
if(a5==null)continue
g=a5.a
f=h.a
e=g.V(0,f)
d=A.D(n,m)
d.k(0,"gid",a4.ax)
d.k(0,"v",g.by(f,a6))
c=A.b([],l)
for(b=p.length,a=0;a<p.length;p.length===b||(0,A.i)(p),++a){a0=p[a]
a1=a0.b
a2=A.D(n,m)
a2.k(0,"t",a1.a)
a3=a1.b
if(a3>=0)a2.k(0,"p",a3)
a3=a1.c
if(a3>=0)a2.k(0,"g",a3)
a3=a1.d
if(a3!==0)a2.k(0,"n",a3)
a3=a1.f
if(a3!=null)a2.k(0,"k",a3)
a3=a1.e
if(J.eg(a3))a2.k(0,"c",A.V(a3))
a3=a1.r
if(a3.length!==0&&a1.w.q(0,e))a2.k(0,"x",A.V(a3))
c.push(A.b([a0.a,a2],o))}d.k(0,"e",c)
d.k(0,"at",++a4.cx)
if(g.Q===B.G)d.k(0,"over",a4.ff())
q.$3(f,"game",d)}},
cZ(){return this.bl(null)},
ff(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.at.a,d=g.e,c=A.mH(A.jV(e.by(f,d.$0()))),b=c.length,a=t.S,a0=A.a7(b,0,!1,a)
for(s=0;s<c.length;s=r){r=s+1
B.a.k(a0,c[s],r)}if(g.c.id){q=e.b
p=B.a.gp(c)
if(!(p>=0&&p<q.length))return A.a(q,p)
o=q[p].b
for(s=0;s<b;++s){if(!(s<q.length))return A.a(q,s)
B.a.k(a0,s,q[s].b===o?1:2)}}q=A.b([],t.f6)
for(p=e.b,n=p.length,m=0;m<p.length;p.length===n||(0,A.i)(p),++m)q.push(g.aq(p[m].a))
p=g.w
if(!p)l=A.a7(c.length,0,!1,a)
else{a=A.b([],t.h1)
for(s=0;s<c.length;++s){if(!(s<q.length))return A.a(q,s)
n=q[s]
k=n==null
j=k?f:n.x
if(j==null)j=1000
i=k?f:n.y
if(i==null)i=0
if(!(s<b))return A.a(a0,s)
h=a0[s]
n=k?f:n.as
a.push(new A.dJ(j,h,i,n!==!1))}l=A.oX(a)}d=d.$0()
b=g.ay
if(typeof d!=="number")return d.b1()
return A.q(["order",c,"ranks",a0,"deltas",l,"ranked",p,"sec",B.j.O(d-b,1000)],t.N,t.z)},
b3(a,b){var s,r,q,p,o
t.d1.a(b)
for(s=this.Q,r=s.length,q=this.d,p=0;p<s.length;s.length===r||(0,A.i)(s),++p){o=s[p]
if(!o.c&&!o.as&&o.z)q.$3(o.a,a,b)}},
c9(){var s,r,q,p=this,o=p.a,n=p.as,m=p.c.a3(),l=A.b([],t.X)
for(s=p.Q,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)l.push(s[q].a3())
return A.q(["code",p.b,"host",o,"st",n.b,"cfg",m,"pub",p.r,"rk",p.w,"m",l,"at",++p.cx],t.N,t.z)},
a5(){this.b3("lobby",this.c9())
var s=this.z
if(s!=null)s.$0()},
dM(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.e.$0(),g=i.a,f=i.c.a3(),e=i.as,d=A.b([],t.X)
for(s=i.Q,r=s.length,q=0;q<s.length;s.length===r||(0,A.i)(s),++q)d.push(s[q].a3())
s=i.ax
r=i.ay
p=i.cx
o=i.k1
n=i.ch
n=A.m(n,A.r(n).c)
m=i.id
l=i.db
k=i.dy
j=i.at
j=j==null?null:j.a.a3()
return A.q(["now",h,"code",i.b,"host",g,"cfg",f,"pub",i.r,"rk",i.w,"st",e.b,"m",d,"gid",s,"start",r,"seq",p,"bots",o,"ban",n,"next",m,"cs",l,"es",k,"state",j],t.N,t.z)},
sf9(a){this.z=t.g5.a(a)},
sdP(a){this.as=t.f5.a(a)}}
A.i9.prototype={
$1(a){t.G.a(a)
return!a.Q&&!a.as},
$S:8}
A.i2.prototype={
$1(a){t.G.a(a)
return!a.c&&a.z},
$S:8}
A.i3.prototype={
$1(a){return t.G.a(a).at},
$S:8}
A.i4.prototype={
$1(a){return t.G.a(a).Q},
$S:8}
A.i5.prototype={
$2(a,b){return typeof a=="string"&&a.length<=16?a:b},
$S:50}
A.i_.prototype={
$1(a){return t.G.a(a).b},
$S:29}
A.hZ.prototype={
$1(a){return!this.a.q(0,A.v(a))},
$S:12}
A.i1.prototype={
$1(a){return t.G.a(a).d},
$S:29}
A.i0.prototype={
$1(a){return!this.a.q(0,A.v(a))},
$S:12}
A.i8.prototype={
$1(a){var s
t.G.a(a)
if(!a.as)s=!a.c&&!a.z
else s=!0
return s},
$S:8}
A.i6.prototype={
$1(a){t.G.a(a)
return!a.c&&!a.as&&a.z},
$S:8}
A.i7.prototype={
$1(a){return this.a-A.d(a)>8000},
$S:1}
A.jw.prototype={
$1(a){return B.e.bh("\u2022",a.h(0,0).length)},
$S:25}
A.cz.prototype={
am(a){var s
if(this.a.a.c!==B.C)return this.c?13-a:a
s=a===2?15:a
return this.c?18-s:s}}
A.ja.prototype={
$1(a){return t.U.a(a).a},
$S:3}
A.jb.prototype={
$1(a){return this.a.q(0,t.U.a(a).a)},
$S:0}
A.jc.prototype={
$1(a){return t.U.a(a).d!=null},
$S:0}
A.jd.prototype={
$1(a){return t.U.a(a).c!==this.a.c},
$S:0}
A.aJ.prototype={}
A.iW.prototype={
$1(a){t.U.a(a)
return a.e!=null||a.f!=null||a.c!==B.a.gp(this.a).c},
$S:0}
A.iX.prototype={
$1(a){return A.ls(this.a,A.b([t.U.a(a)],t.Y))==null},
$S:0}
A.iY.prototype={
$1(a){return t.U.a(a).c!==B.a.gp(this.a).c},
$S:0}
A.jo.prototype={
$1(a){t.v.a(a)
if(A.c_(this.a,a)==null)B.a.j(this.b,a)},
$S:53}
A.jp.prototype={
$1(a){t.U.a(a)
return a.e==null&&a.f==null},
$S:0}
A.jq.prototype={
$1(a){return J.M(t.v.a(a))>1},
$S:7}
A.jr.prototype={
$1(a){return A.c_(this.a,A.b([t.U.a(a)],t.Y))==null},
$S:0}
A.js.prototype={
$1(a){return t.U.a(a).d==null},
$S:0}
A.jH.prototype={
$1(a){var s=this,r=a.f.a,q=s.a
if(r===q){r=s.b.$2(a,q)
if(typeof r!=="number")return A.by(r)
r=1000+r}else r=r===s.c?s.b.$2(a,q):-1
return r},
$S:3}
A.j8.prototype={
$1(a){var s,r,q,p,o,n,m
t.v.a(a)
s=A.b([],t.Y)
for(r=a.length,q=this.a,p=this.b,o=0;o<a.length;a.length===r||(0,A.i)(a),++o){n=a[o]
m=n.c
m=n.f.a===p?100+B.a.V(B.af,m):B.a.V(B.aN,m)
if(m>q.a)s.push(n)}return s.length===0?a:s},
$S:21}
A.jf.prototype={
$1(a){return A.e8(t.U.a(a))===0},
$S:0}
A.jz.prototype={
$1(a){return t.U.a(a).c===B.a.gp(this.a).c},
$S:0}
A.jA.prototype={
$1(a){t.U.a(a)
return!(a.f!=null&&a.c===0)&&a.c!==14},
$S:0}
A.j1.prototype={
$1(a){return t.U.a(a).c===B.a.gp(this.a).c},
$S:0}
A.j2.prototype={
$1(a){return t.U.a(a).f},
$S:54}
A.j3.prototype={
$1(a){return t.U.a(a).f==B.a.gp(this.a).f},
$S:0}
A.j4.prototype={
$1(a){return t.U.a(a).c===14},
$S:0}
A.j7.prototype={
$1(a){t.U.a(a)
return this.a&&a.c===14?1:a.c},
$S:3}
A.j5.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return J.aG(s.$1(a),s.$1(b))},
$S:6}
A.j6.prototype={
$1(a){return J.H(this.a.$1(t.U.a(a)),this.b)},
$S:0}
A.jy.prototype={
$2(a,b){return A.d(a)+A.ec(A.d(b))},
$S:4}
A.aC.prototype={
ac(){return"Phase."+this.b}}
A.aQ.prototype={
aF(a,b){var s=this.as,r=s.h(0,a)
r=(r==null?0:r)+b
s.k(0,a,r)
return r},
A(a){return this.aF(a,1)},
a3(){var s=this
return A.q(["id",s.a,"tm",s.b,"hand",A.V(s.c),"rank",s.d,"el",s.e,"pts",s.f,"f",s.r,"lr",s.w,"pc",s.x,"w",s.y,"fr",s.z,"to",s.Q,"st",s.as],t.N,t.z)},
saB(a){this.c=t.v.a(a)},
sdO(a){this.as=t.g6.a(a)}}
A.bO.prototype={
a3(){var s=this
return[s.a.b,s.b,s.c,s.d]}}
A.fG.prototype={
gT(){return new A.bx(this.eG(),t.gL)},
eG(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gT(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.b,n=0
case 2:if(!(n<o.length)){r=4
break}m=o[n]
r=m.d===0&&m.e===0?5:6
break
case 5:r=7
return a.b=n,1
case 7:case 6:case 3:++n
r=2
break
case 4:return 0
case 1:return a.c=p.at(-1),3}}}},
V(a,b){return B.a.Y(this.b,new A.fH(b))},
a8(){var s,r=this,q=r.e
q=q.length===0?B.b:B.a.gD(q)
s=r.ay
return new A.cz(r.a,q,s<r.cy,s<r.db,r.z,r.go,r.k1)},
a3(){var s,r,q,p,o,n,m,l,k,j=this,i=t.N,h=t.z,g=A.D(i,h),f=j.a
g.k(0,"cfg",f.a3())
s=A.b([],t.X)
for(r=j.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.i)(r),++p)s.push(r[p].a3())
g.k(0,"pl",s)
g.k(0,"draw",A.V(j.c))
g.k(0,"disc",A.V(j.d))
s=t.E
r=A.b([],s)
for(q=j.e,o=q.length,p=0;p<q.length;q.length===o||(0,A.i)(q),++p)r.push(A.V(q[p]))
g.k(0,"pile",r)
r=j.f
g.k(0,"top",r==null?null:r.gJ())
g.k(0,"cur",j.r)
g.k(0,"dir",j.w)
g.k(0,"last",j.x)
r=j.y
r=A.m(r,A.r(r).c)
g.k(0,"passed",r)
r=j.z
r=A.m(r,A.r(r).c)
g.k(0,"drawn",r)
g.k(0,"ph",j.Q.b)
r=j.as
g.k(0,"pend",r==null?null:r.a3())
g.k(0,"ex",j.at)
g.k(0,"r",j.ax)
g.k(0,"tn",j.ay)
g.k(0,"v",j.ch)
g.k(0,"dl",j.CW)
g.k(0,"rdl",j.cx)
g.k(0,"rev",j.cy)
g.k(0,"sil",j.db)
g.k(0,"rush",j.dx)
g.k(0,"dbl",j.dy)
g.k(0,"ef",j.fr)
g.k(0,"ord",j.fx)
if(f.a.c!==B.f){f=j.fy
r=j.go
q=j.id
o=j.k1
n=j.k2
m=j.k3
s=A.b([],s)
for(l=j.k4,k=l.length,p=0;p<l.length;l.length===k||(0,A.i)(l),++p)s.push(A.V(l[p]))
l=j.ok
l=A.m(l,A.r(l).c)
k=j.p1
k=A.m(k,A.r(k).c)
g.E(0,A.q(["fall",f,"ask",r,"debt",q,"dv",o,"clm",n,"dead",m,"fr",s,"fd",l,"wt",k,"hz",j.p2,"die",j.p3,"sc",j.p4,"dp",j.R8,"inf",j.RG],i,h))}return g},
e0(a){var s,r,q,p=this
if(p.a.a.c===B.n){s=p.Q
s=s===B.J||s===B.G}else s=!0
if(s)s=p.p2
else{s=A.b([],t.p)
for(r=0;q=p.p2,r<q.length;++r)s.push(r===a?q[r]:A.oV(q[r]))}return s},
by(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=a==null?-1:h.V(0,a),f=t.N,e=t.z,d=A.D(f,e)
d.k(0,"me",g)
s=h.a
d.k(0,"cfg",s.a3())
r=A.b([],t.ez)
for(q=h.b,p=q.length,o=t.K,n=0;n<q.length;q.length===p||(0,A.i)(q),++n){m=q[n]
l=A.D(f,o)
l.k(0,"id",m.a)
l.k(0,"tm",m.b)
l.k(0,"n",m.c.length)
l.k(0,"rank",m.d)
l.k(0,"el",m.e)
l.k(0,"pts",m.f)
l.k(0,"f",m.r)
l.k(0,"lr",m.w)
l.k(0,"w",m.y>b)
if(h.Q===B.G)l.k(0,"st",m.as)
r.push(l)}d.k(0,"pl",r)
if(g<0||s.a.c===B.o)r=B.bV
else{if(!(g>=0&&g<q.length))return A.a(q,g)
r=A.V(q[g].c)}d.k(0,"hand",r)
d.k(0,"draw",h.c.length)
d.k(0,"seen",A.V(h.d))
s=s.a.c
if(s===B.D){r=A.b([],t.t)
for(p=h.e,o=p.length,n=0;n<p.length;p.length===o||(0,A.i)(p),++n)r.push(J.M(p[n]))
d.k(0,"sz",r)}else{r=A.b([],t.E)
for(p=h.e,o=p.length,n=0;n<p.length;p.length===o||(0,A.i)(p),++n)r.push(A.V(p[n]))
d.k(0,"pile",r)}r=h.f
d.k(0,"top",r==null?null:r.gJ())
d.k(0,"cur",h.r)
d.k(0,"dir",h.w)
d.k(0,"last",h.x)
r=h.y
r=A.m(r,A.r(r).c)
d.k(0,"passed",r)
if(g===h.r){r=h.z
r=A.m(r,A.r(r).c)}else r=B.K
d.k(0,"drawn",r)
d.k(0,"drew",h.z.a!==0)
if(g>=0){if(!(g<q.length))return A.a(q,g)
r=q[g].x}else r=!1
d.k(0,"pc",r)
d.k(0,"ph",h.Q.b)
r=h.as
d.k(0,"pend",r==null?null:r.a3())
d.k(0,"ex",h.at)
d.k(0,"r",h.ax)
d.k(0,"tn",h.ay)
d.k(0,"v",h.ch)
d.k(0,"left",h.CW-b)
d.k(0,"rleft",h.cx-b)
r=h.ay
q=h.cy
d.k(0,"rev",r<q?q-r:0)
r=h.ay
q=h.db
d.k(0,"sil",r<q?q-r:0)
r=h.ay
q=h.dx
d.k(0,"rush",r<q?q-r:0)
d.k(0,"dbl",h.dy)
d.k(0,"ord",h.fx)
if(s!==B.f){e=A.D(f,e)
e.k(0,"fall",h.fy)
e.k(0,"ask",h.go)
e.k(0,"debt",h.id)
e.k(0,"dv",h.k1)
e.k(0,"clm",h.k2)
e.k(0,"dead",h.k3)
if(h.k4.length!==0){s=A.b([],t.E)
for(r=h.k4,q=r.length,p=t.s,n=0;n<r.length;r.length===q||(0,A.i)(r),++n){k=r[n]
o=A.b([],p)
for(l=B.a.gv(k);l.m();){j=l.gn()
o.push(h.ok.q(0,j.a)?"":j.gJ())}s.push(o)}e.k(0,"fr",s)}s=h.p1
s=A.m(s,A.r(s).c)
e.k(0,"wt",s)
if(h.p2.length!==0)e.k(0,"hz",h.e0(g))
e.k(0,"die",h.p3)
s=h.p4
if(s.length!==0)e.k(0,"sc",s)
s=h.R8
if(s.length!==0)e.k(0,"dp",s)
f=A.D(f,t.S)
for(s=h.RG,s=new A.cg(s,A.r(s).i("cg<1,2>")).gv(0);s.m();){i=s.d
r=i.a
if(!B.e.cj(r,"_"))f.k(0,r,i.b)}e.k(0,"inf",f)
d.E(0,e)}return d},
saA(a){this.c=t.v.a(a)},
saH(a){this.d=t.v.a(a)},
saL(a){this.e=t.B.a(a)},
sar(a){this.y=t.I.a(a)},
saI(a){this.z=t.I.a(a)},
sfb(a){this.Q=t.R.a(a)},
sc6(a){this.at=t.aG.a(a)},
sbv(a){this.fx=t.L.a(a)},
sdu(a){this.fy=t.L.a(a)},
sdt(a){this.k3=t.L.a(a)},
sbe(a){this.k4=t.B.a(a)},
sbd(a){this.ok=t.I.a(a)},
sbg(a){this.p1=t.I.a(a)},
saC(a){this.p2=t.aG.a(a)},
saS(a){this.p4=t.L.a(a)},
sbr(a){this.R8=t.L.a(a)},
sdv(a){this.RG=t.g6.a(a)}}
A.fH.prototype={
$1(a){return t.k.a(a).a===this.a},
$S:13}
A.bo.prototype={}
A.fI.prototype={
gdG(){var s=this.to.h(0,"tr")
return s==null?-1:s},
gbx(){var s,r,q,p,o=this.c.length,n=this.to.h(0,"lead")
if(n==null)n=0
s=this.p3
if(s.length!==o)return B.b
r=A.b([],t.Y)
for(q=0;q<o;++q){p=B.c.u(n+q,o)
if(!(p<s.length))return A.a(s,p)
p=s[p]
if(p.length!==0){p=B.a.gp(p)
if(p!=null)r.push(p)}}return r},
gaK(){var s=this,r=!1
if(s.ay===B.h)if(s.to.h(0,"hold")==null){r=s.a
r=s.b.a.c===B.o?s.p4.q(0,r):s.x===r}return r},
gdB(){return this.ay===B.F&&B.a.G(this.CW,new A.fJ(this))},
gT(){return new A.bx(this.eH(),t.gL)},
eH(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gT(a,b,c){if(b===1){p.push(c)
r=q}for(;;)switch(r){case 0:o=s.c,n=0
case 2:if(!(n<o.length)){r=4
break}m=o[n]
r=m.d===0&&m.e===0?5:6
break
case 5:r=7
return a.b=n,1
case 7:case 6:case 3:++n
r=2
break
case 4:return 0
case 1:return a.c=p.at(-1),3}}}},
gbw(){var s=this,r=s.r
r=r.length===0?B.b:B.a.gD(r)
return new A.cz(s.b,r,s.fr>0,s.fx>0,s.as,s.k2,s.k4)},
gaD(){var s,r,q,p,o,n,m,l=this,k=l.x1
if(k===$){if(!l.gaK())s=B.X
else{r=l.b.a.c
A:{if(B.A===r){q=l.to.h(0,"bid")
if((q==null?0:q)===0){q=A.b([],t.u)
for(p=A.lF(l.d,l.gbx(),l.gdG()),o=p.length,n=t.Y,m=0;m<p.length;p.length===o||(0,A.i)(p),++m)q.push(A.b([p[m]],n))}else q=B.X
break A}if(B.p===r){q=A.b([],t.u)
for(p=l.to,p=A.lG(l.d,l.gbx(),p.h(0,"hb")===1,p.h(0,"first")===1),o=p.length,n=t.Y,m=0;m<p.length;p.length===o||(0,A.i)(p),++m)q.push(A.b([p[m]],n))
break A}if(B.q===r){if(l.at){q=A.b([],t.u)
for(p=l.d,o=p.length,n=t.Y,m=0;m<p.length;p.length===o||(0,A.i)(p),++m)q.push(A.b([p[m]],n))}else q=B.X
break A}if(B.B===r||B.u===r||B.v===r||B.w===r||B.n===r||B.x===r){q=B.X
break A}q=A.bA(l.gbw(),l.d)
break A}s=q}l.x1!==$&&A.p2()
k=l.x1=s}return k},
gdq(){var s,r=this,q=r.b.a.c
A:{s=!1
if(B.f===q){if(r.gaK())s=r.r.length!==0||r.at||r.gaD().length===0
break A}if(B.m===q||B.y===q){s=r.gaK()&&r.at
break A}if(B.C===q){s=r.gaK()&&r.r.length!==0
break A}break A}return s}}
A.fJ.prototype={
$1(a){return J.z(t.L.a(a),0)===this.a.a},
$S:5}
A.f.prototype={}
A.ju.prototype={
$1(a){return A.iU(v.G.self).postMessage(B.at.eV(a,null))},
$S:55}
A.jt.prototype={
$1(a){var s,r,q=A.iU(a).data
q.toString
s=t.j.a(B.at.eT(A.v(q),null))
q=this.a
r=q.a
if(r!=null)return r.f0(s)
r=this.b
q.a=A.mJ(s,r)
r.$1(["ready"])},
$S:56};(function aliases(){var s=J.b0.prototype
s.dT=s.t
s=A.e.prototype
s.dS=s.fh
s=A.O.prototype
s.dR=s.a4
s=A.cC.prototype
s.dU=s.a_})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._instance_1i,q=hunkHelpers._static_1,p=hunkHelpers._static_0,o=hunkHelpers.installStaticTearOff,n=hunkHelpers._instance_1u,m=hunkHelpers._instance_2u
s(J,"nW","mR",57)
r(J.u.prototype,"gae","q",11)
r(A.aU.prototype,"gae","q",11)
q(A,"o8","o9",25)
q(A,"on","ng",15)
q(A,"oo","nh",15)
q(A,"op","ni",15)
p(A,"lE","oi",14)
r(A.aF.prototype,"gae","q",11)
r(A.y.prototype,"gae","q",11)
q(A,"ot","nL",26)
o(A,"kg",1,null,["$3$onError$radix","$1"],["cZ",function(a){return A.cZ(a,null,null)}],45,0)
r(A.e.prototype,"gae","q",11)
o(A,"oR",2,null,["$1$2","$2"],["lM",function(a,b){return A.lM(a,b,t.H)}],40,0)
n(A.O.prototype,"geo","c2",22)
m(A.c5.prototype,"gd1","b8",17)
m(A.c8.prototype,"gd1","b8",17)
n(A.ct.prototype,"gen","c0",2)
n(A.cA.prototype,"gdl","ad",22)
s(A,"kq","e7",17)
q(A,"oZ","oL",0)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.F,null)
q(A.F,[A.jY,J.dj,A.cv,J.b9,A.e,A.c6,A.N,A.ac,A.L,A.ip,A.bl,A.cj,A.a4,A.bq,A.cw,A.ca,A.bh,A.ad,A.ay,A.bD,A.aV,A.aR,A.iw,A.hF,A.cO,A.fV,A.ci,A.bk,A.ch,A.dn,A.e3,A.cF,A.iS,A.ax,A.dY,A.e5,A.cP,A.az,A.dV,A.iA,A.e2,A.bu,A.y,A.db,A.dd,A.iK,A.bc,A.dW,A.dE,A.cx,A.iH,A.eZ,A.b1,A.aw,A.bR,A.dZ,A.e_,A.e4,A.ao,A.d7,A.o,A.ia,A.O,A.fK,A.dJ,A.as,A.hY,A.cz,A.aJ,A.aQ,A.bO,A.fG,A.bo,A.fI,A.f])
q(J.dj,[J.dm,J.cc,J.ce,J.bK,J.bL,J.bJ,J.bi])
q(J.ce,[J.b0,J.u,A.bn,A.co])
q(J.b0,[J.dF,J.br,J.aO])
r(J.dl,A.cv)
r(J.fQ,J.u)
q(J.bJ,[J.bI,J.cd])
q(A.e,[A.aU,A.t,A.bm,A.n,A.cB,A.aS,A.bg,A.cI,A.dU,A.bx])
q(A.aU,[A.ba,A.cU])
r(A.cH,A.ba)
r(A.cG,A.cU)
r(A.aK,A.cG)
q(A.N,[A.bb,A.aP,A.e0])
q(A.ac,[A.da,A.di,A.d9,A.dP,A.jk,A.jm,A.iE,A.iD,A.iC,A.iB,A.jD,A.jC,A.jB,A.jK,A.jO,A.jM,A.jN,A.iN,A.eI,A.eG,A.eH,A.ev,A.ez,A.eA,A.eB,A.eC,A.eD,A.eE,A.ew,A.et,A.ey,A.er,A.es,A.fc,A.f9,A.fa,A.fb,A.f_,A.f2,A.f3,A.f1,A.fg,A.fh,A.fe,A.ff,A.f6,A.f4,A.h8,A.he,A.h9,A.ha,A.hb,A.hc,A.hd,A.h7,A.hE,A.hg,A.hh,A.hj,A.hk,A.hi,A.hl,A.hm,A.hn,A.ho,A.hp,A.hA,A.hC,A.hD,A.hq,A.ht,A.hv,A.hw,A.fi,A.im,A.io,A.ih,A.ii,A.ij,A.ik,A.il,A.ib,A.ic,A.id,A.ie,A.fk,A.fs,A.fl,A.fv,A.ft,A.fu,A.fq,A.fr,A.fw,A.fy,A.fo,A.fm,A.fz,A.fE,A.fC,A.fD,A.fB,A.fF,A.eh,A.ei,A.ej,A.eK,A.eW,A.eX,A.eY,A.h3,A.h5,A.h6,A.iz,A.iy,A.h_,A.fY,A.fZ,A.h1,A.h0,A.h2,A.iu,A.eo,A.ep,A.ek,A.el,A.em,A.eV,A.eU,A.eQ,A.eR,A.eT,A.eM,A.eN,A.eP,A.hM,A.hL,A.hJ,A.hK,A.hP,A.hR,A.hT,A.hV,A.hQ,A.hW,A.ir,A.fO,A.fN,A.i9,A.i2,A.i3,A.i4,A.i_,A.hZ,A.i1,A.i0,A.i8,A.i6,A.i7,A.jw,A.ja,A.jb,A.jc,A.jd,A.iW,A.iX,A.iY,A.jo,A.jp,A.jq,A.jr,A.js,A.jH,A.j8,A.jf,A.jz,A.jA,A.j1,A.j2,A.j3,A.j4,A.j7,A.j6,A.fH,A.fJ,A.ju,A.jt])
q(A.da,[A.eJ,A.fR,A.jl,A.fX,A.iL,A.jg,A.j_,A.jE,A.jL,A.jQ,A.jP,A.iO,A.eu,A.ex,A.eF,A.eq,A.f0,A.f5,A.f7,A.f8,A.hz,A.hy,A.hf,A.hB,A.hu,A.ig,A.fx,A.fp,A.fn,A.fA,A.eL,A.h4,A.iv,A.en,A.eO,A.eS,A.hN,A.hI,A.hO,A.hS,A.hU,A.hX,A.it,A.iq,A.is,A.i5,A.j5,A.jy])
q(A.L,[A.bM,A.cD,A.dp,A.dS,A.dM,A.dX,A.cf,A.d4,A.aH,A.cE,A.dR,A.bQ,A.dc])
q(A.t,[A.P,A.c9,A.al,A.am,A.cg])
q(A.P,[A.cy,A.B,A.bp,A.e1])
r(A.bd,A.bm)
r(A.bG,A.aS)
r(A.bF,A.bg)
q(A.ay,[A.bw,A.bS])
q(A.bw,[A.a5,A.bT])
r(A.bU,A.bS)
q(A.bD,[A.c7,A.bf])
q(A.aR,[A.bE,A.cN])
q(A.bE,[A.aL,A.aN])
r(A.bH,A.di)
r(A.cr,A.cD)
q(A.dP,[A.dN,A.bC])
r(A.bj,A.aP)
q(A.co,[A.cl,A.bN])
q(A.bN,[A.cJ,A.cL])
r(A.cK,A.cJ)
r(A.cm,A.cK)
r(A.cM,A.cL)
r(A.cn,A.cM)
q(A.cm,[A.dv,A.dw])
q(A.cn,[A.dx,A.dy,A.dz,A.dA,A.dB,A.cp,A.dC])
r(A.bV,A.dX)
q(A.d9,[A.iF,A.iG,A.iQ,A.iP,A.j0,A.hr,A.hs,A.fL,A.fM])
r(A.aF,A.cN)
r(A.dq,A.cf)
r(A.fS,A.db)
q(A.dd,[A.fU,A.fT])
r(A.iJ,A.iK)
q(A.aH,[A.bP,A.dh])
q(A.dW,[A.af,A.a3,A.b4,A.an,A.I,A.U,A.Y,A.aZ,A.aI,A.a6,A.b2,A.aC])
r(A.cA,A.O)
q(A.cA,[A.d6,A.d8,A.df,A.dT,A.ds,A.dt,A.cC,A.dG,A.dI,A.ct])
q(A.df,[A.de,A.dK,A.du,A.dD])
q(A.cC,[A.c5,A.c8])
s(A.cU,A.y)
s(A.cJ,A.y)
s(A.cK,A.ad)
s(A.cL,A.y)
s(A.cM,A.ad)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{c:"int",A:"double",ab:"num",p:"String",j:"bool",aw:"Null",k:"List",F:"Object",a_:"Map",R:"JSObject"},mangledNames:{},types:["j(o)","j(c)","c(c)","c(o)","c(c,c)","j(k<c>)","c(o,o)","j(k<o>)","j(as)","c(c,o)","o(o,o)","j(F?)","j(p)","j(aQ)","~()","~(~())","aw()","c(o,c)","o()","~(F?,F?)","A(c)","k<o>(k<o>)","~(c)","o(k<o>)","c(c,k<o>)","p(ck)","@(@)","j(+path,taken(k<c>,k<c>))","j(af)","p(as)","c(k<o>,k<o>)","j(bo)","aw(~())","@(p)","c(a3)","p(j)","p(a6)","p(Y)","aw(@)","p(af)","0^(0^,0^)<ab>","@(@,p)","j(@)","c(+path,taken(k<c>,k<c>),+path,taken(k<c>,k<c>))","j(p,c)","c(p{onError:c(p)?,radix:c?})","c()","~(p,p,a_<p,@>)","~(dQ)","c(c,+path,taken(k<c>,k<c>))","p(@,p)","c(ao,ao)","c(c,k<c>)","~(k<o>)","an?(o)","~(k<@>)","~(R)","c(@,@)","A(o)","c(k<o>)","j(c,c)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.a5&&a.b(c.a)&&b.b(c.b),"2;path,taken":(a,b)=>c=>c instanceof A.bT&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.bU&&a.b(d.a)&&b.b(d.b)&&c.b(d.c)}}
A.nC(v.typeUniverse,JSON.parse('{"aO":"b0","dF":"b0","br":"b0","p9":"bn","dm":{"j":[],"G":[]},"cc":{"G":[]},"ce":{"R":[]},"b0":{"R":[]},"u":{"k":["1"],"t":["1"],"R":[],"e":["1"]},"dl":{"cv":[]},"fQ":{"u":["1"],"k":["1"],"t":["1"],"R":[],"e":["1"]},"b9":{"J":["1"]},"bJ":{"A":[],"ab":[],"av":["ab"]},"bI":{"A":[],"c":[],"ab":[],"av":["ab"],"G":[]},"cd":{"A":[],"ab":[],"av":["ab"],"G":[]},"bi":{"p":[],"av":["p"],"hH":[],"G":[]},"aU":{"e":["2"]},"c6":{"J":["2"]},"ba":{"aU":["1","2"],"e":["2"],"e.E":"2"},"cH":{"ba":["1","2"],"aU":["1","2"],"t":["2"],"e":["2"],"e.E":"2"},"cG":{"y":["2"],"k":["2"],"aU":["1","2"],"t":["2"],"e":["2"]},"aK":{"cG":["1","2"],"y":["2"],"k":["2"],"aU":["1","2"],"t":["2"],"e":["2"],"y.E":"2","e.E":"2"},"bb":{"N":["3","4"],"a_":["3","4"],"N.K":"3","N.V":"4"},"bM":{"L":[]},"t":{"e":["1"]},"P":{"t":["1"],"e":["1"]},"cy":{"P":["1"],"t":["1"],"e":["1"],"P.E":"1","e.E":"1"},"bl":{"J":["1"]},"bm":{"e":["2"],"e.E":"2"},"bd":{"bm":["1","2"],"t":["2"],"e":["2"],"e.E":"2"},"cj":{"J":["2"]},"B":{"P":["2"],"t":["2"],"e":["2"],"P.E":"2","e.E":"2"},"n":{"e":["1"],"e.E":"1"},"a4":{"J":["1"]},"cB":{"e":["1"],"e.E":"1"},"bq":{"J":["1"]},"aS":{"e":["1"],"e.E":"1"},"bG":{"aS":["1"],"t":["1"],"e":["1"],"e.E":"1"},"cw":{"J":["1"]},"c9":{"t":["1"],"e":["1"],"e.E":"1"},"ca":{"J":["1"]},"bg":{"e":["+(c,1)"],"e.E":"+(c,1)"},"bF":{"bg":["1"],"t":["+(c,1)"],"e":["+(c,1)"],"e.E":"+(c,1)"},"bh":{"J":["+(c,1)"]},"bp":{"P":["1"],"t":["1"],"e":["1"],"P.E":"1","e.E":"1"},"a5":{"bw":[],"ay":[]},"bT":{"bw":[],"ay":[]},"bU":{"bS":[],"ay":[]},"bD":{"a_":["1","2"]},"c7":{"bD":["1","2"],"a_":["1","2"]},"cI":{"e":["1"],"e.E":"1"},"aV":{"J":["1"]},"bf":{"bD":["1","2"],"a_":["1","2"]},"bE":{"aR":["1"],"b3":["1"],"t":["1"],"e":["1"]},"aL":{"bE":["1"],"aR":["1"],"b3":["1"],"t":["1"],"e":["1"]},"aN":{"bE":["1"],"aR":["1"],"b3":["1"],"t":["1"],"e":["1"]},"di":{"ac":[],"aM":[]},"bH":{"ac":[],"aM":[]},"cr":{"L":[]},"dp":{"L":[]},"dS":{"L":[]},"cO":{"l6":[]},"ac":{"aM":[]},"d9":{"ac":[],"aM":[]},"da":{"ac":[],"aM":[]},"dP":{"ac":[],"aM":[]},"dN":{"ac":[],"aM":[]},"bC":{"ac":[],"aM":[]},"dM":{"L":[]},"aP":{"N":["1","2"],"k_":["1","2"],"a_":["1","2"],"N.K":"1","N.V":"2"},"al":{"t":["1"],"e":["1"],"e.E":"1"},"ci":{"J":["1"]},"am":{"t":["1"],"e":["1"],"e.E":"1"},"bk":{"J":["1"]},"cg":{"t":["b1<1,2>"],"e":["b1<1,2>"],"e.E":"b1<1,2>"},"ch":{"J":["b1<1,2>"]},"bj":{"aP":["1","2"],"N":["1","2"],"k_":["1","2"],"a_":["1","2"],"N.K":"1","N.V":"2"},"bw":{"ay":[]},"bS":{"ay":[]},"dn":{"n6":[],"hH":[]},"e3":{"cu":[],"ck":[]},"dU":{"e":["cu"],"e.E":"cu"},"cF":{"J":["cu"]},"bn":{"R":[],"G":[]},"co":{"R":[]},"cl":{"kI":[],"R":[],"G":[]},"bN":{"ak":["1"],"R":[]},"cm":{"y":["A"],"k":["A"],"ak":["A"],"t":["A"],"R":[],"e":["A"],"ad":["A"]},"cn":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"]},"dv":{"y":["A"],"k":["A"],"ak":["A"],"t":["A"],"R":[],"e":["A"],"ad":["A"],"G":[],"y.E":"A"},"dw":{"y":["A"],"k":["A"],"ak":["A"],"t":["A"],"R":[],"e":["A"],"ad":["A"],"G":[],"y.E":"A"},"dx":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dy":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dz":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dA":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dB":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"cp":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dC":{"y":["c"],"k":["c"],"ak":["c"],"t":["c"],"R":[],"e":["c"],"ad":["c"],"G":[],"y.E":"c"},"dX":{"L":[]},"bV":{"L":[]},"cP":{"dQ":[]},"az":{"J":["1"]},"bx":{"e":["1"],"e.E":"1"},"aF":{"aR":["1"],"kT":["1"],"b3":["1"],"t":["1"],"e":["1"]},"bu":{"J":["1"]},"N":{"a_":["1","2"]},"aR":{"b3":["1"],"t":["1"],"e":["1"]},"cN":{"aR":["1"],"b3":["1"],"t":["1"],"e":["1"]},"e0":{"N":["p","@"],"a_":["p","@"],"N.K":"p","N.V":"@"},"e1":{"P":["p"],"t":["p"],"e":["p"],"P.E":"p","e.E":"p"},"cf":{"L":[]},"dq":{"L":[]},"A":{"ab":[],"av":["ab"]},"bc":{"av":["bc"]},"c":{"ab":[],"av":["ab"]},"k":{"t":["1"],"e":["1"]},"ab":{"av":["ab"]},"cu":{"ck":[]},"b3":{"t":["1"],"e":["1"]},"p":{"av":["p"],"hH":[]},"dW":{"aq":[]},"d4":{"L":[]},"cD":{"L":[]},"aH":{"L":[]},"bP":{"L":[]},"dh":{"L":[]},"cE":{"L":[]},"dR":{"L":[]},"bQ":{"L":[]},"dc":{"L":[]},"dE":{"L":[]},"cx":{"L":[]},"bR":{"n9":[]},"dZ":{"k2":[]},"e_":{"k2":[]},"af":{"aq":[]},"a3":{"aq":[]},"b4":{"aq":[]},"an":{"aq":[]},"I":{"aq":[]},"U":{"aq":[]},"Y":{"aq":[]},"aZ":{"aq":[]},"aI":{"aq":[]},"a6":{"aq":[]},"d6":{"O":[]},"d8":{"O":[]},"df":{"O":[]},"de":{"O":[]},"dK":{"O":[]},"du":{"O":[]},"dD":{"O":[]},"dT":{"O":[]},"ds":{"O":[]},"dt":{"O":[]},"cC":{"O":[]},"c5":{"O":[]},"c8":{"O":[]},"dG":{"O":[]},"dI":{"O":[]},"ct":{"O":[]},"cA":{"O":[]},"b2":{"aq":[]},"aC":{"aq":[]},"mN":{"k":["c"],"t":["c"],"e":["c"]},"ne":{"k":["c"],"t":["c"],"e":["c"]},"nd":{"k":["c"],"t":["c"],"e":["c"]},"mL":{"k":["c"],"t":["c"],"e":["c"]},"nb":{"k":["c"],"t":["c"],"e":["c"]},"mM":{"k":["c"],"t":["c"],"e":["c"]},"nc":{"k":["c"],"t":["c"],"e":["c"]},"mw":{"k":["A"],"t":["A"],"e":["A"]},"mx":{"k":["A"],"t":["A"],"e":["A"]}}'))
A.nB(v.typeUniverse,JSON.parse('{"cU":2,"bN":1,"cN":1,"db":2,"dd":2}'))
var u={c:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.X
return{bj:s("aI"),h:s("a6"),e8:s("av<@>"),cZ:s("aZ"),fu:s("bc"),Q:s("t<@>"),bU:s("L"),Z:s("aM"),U:s("o"),fp:s("f"),dI:s("I"),A:s("aN<Y>"),W:s("Y"),hf:s("e<@>"),Y:s("u<o>"),m:s("u<f>"),u:s("u<k<o>>"),eG:s("u<k<F>>"),E:s("u<k<p>>"),gP:s("u<k<@>>"),p:s("u<k<c>>"),fq:s("u<k<o?>>"),ez:s("u<a_<p,F>>"),X:s("u<a_<p,@>>"),J:s("u<F>"),c:s("u<aQ>"),cO:s("u<bo>"),h1:s("u<dJ>"),x:s("u<+path,taken(k<c>,k<c>)>"),cA:s("u<+(c,f)>"),n:s("u<+(c,c)>"),ej:s("u<+(c,p,a_<p,@>)>"),d:s("u<as>"),s:s("u<p>"),C:s("u<af>"),dA:s("u<ao>"),e:s("u<j>"),w:s("u<A>"),o:s("u<@>"),t:s("u<c>"),bS:s("u<o?>"),f6:s("u<as?>"),T:s("cc"),q:s("R"),D:s("aO"),aU:s("ak<@>"),v:s("k<o>"),B:s("k<k<o>>"),aG:s("k<k<c>>"),dy:s("k<p>"),aJ:s("k<ao>"),j:s("k<@>"),L:s("k<c>"),d1:s("a_<p,@>"),g6:s("a_<p,c>"),f:s("a_<@,@>"),d_:s("B<a3,c>"),bx:s("B<p,j>"),bt:s("B<p,c>"),eJ:s("B<j,p>"),fV:s("B<c,c>"),eI:s("B<o,an?>"),P:s("aw"),K:s("F"),R:s("aC"),e_:s("an"),k:s("aQ"),a:s("a3"),bI:s("bo"),gT:s("pb"),bQ:s("+()"),b:s("+path,taken(k<c>,k<c>)"),cz:s("cu"),G:s("as"),f5:s("b2"),I:s("b3<c>"),l:s("l6"),N:s("p"),gQ:s("p(ck)"),g9:s("p(j)"),_:s("af"),aF:s("dQ"),dm:s("G"),ak:s("br"),cc:s("n<p>"),gU:s("n<af>"),dD:s("n<c>"),fj:s("a4<p>"),g2:s("ao"),gL:s("bx<c>"),y:s("j"),bB:s("j(p)"),a2:s("j(af)"),fT:s("j(c)"),i:s("A"),z:s("@"),S:s("c"),gz:s("c(a3)"),e4:s("c(p)"),dF:s("c(c)"),eH:s("kK<aw>?"),an:s("R?"),g:s("k<@>?"),fF:s("a_<@,@>?"),V:s("F?"),ft:s("an?(o)"),dk:s("p?"),ey:s("p(ck)?"),O:s("e2?"),fQ:s("j?"),cD:s("A?"),h6:s("c?"),ck:s("c(p)?"),cg:s("ab?"),g5:s("~()?"),H:s("ab"),r:s("~"),M:s("~()"),fH:s("~(p,@)"),F:s("~(dQ)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.bE=J.dj.prototype
B.a=J.u.prototype
B.c=J.bI.prototype
B.j=J.bJ.prototype
B.e=J.bi.prototype
B.bF=J.aO.prototype
B.bG=J.ce.prototype
B.ah=A.cl.prototype
B.aP=J.dF.prototype
B.an=J.br.prototype
B.H=new A.aI(0,"easy")
B.ao=new A.aI(1,"normal")
B.ap=new A.aI(2,"hard")
B.aq=new A.aI(3,"expert")
B.a2=new A.bH(A.oR(),A.X("bH<c>"))
B.aV=new A.ca(A.X("ca<0&>"))
B.ar=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.aW=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.b0=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.aX=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.b_=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.aZ=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.aY=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.as=function(hooks) { return hooks; }

B.at=new A.fS()
B.b1=new A.dE()
B.i=new A.ip()
B.a3=new A.iA()
B.b2=new A.dZ()
B.b3=new A.aJ(0,!1,!1,!0,!1)
B.au=new A.aJ(0,!1,!1,!1,!0)
B.av=new A.aJ(0,!0,!1,!1,!1)
B.aw=new A.aJ(0,!1,!1,!1,!1)
B.b4=new A.aJ(2,!1,!1,!1,!1)
B.ax=new A.aJ(0,!1,!0,!1,!1)
B.a4=new A.aZ(0,"none")
B.be=new A.aZ(1,"one")
B.ay=new A.aZ(2,"untilPlayable")
B.bf=new A.bc(12e4)
B.f=new A.U(15,"chaos")
B.bm=new A.I(B.f,0,"classic")
B.a5=new A.I(B.f,5,"duel")
B.m=new A.U(0,"quinze")
B.C=new A.U(1,"president")
B.u=new A.U(10,"dames")
B.v=new A.U(11,"reversi")
B.w=new A.U(12,"morpion")
B.n=new A.U(13,"navale")
B.x=new A.U(14,"yams")
B.y=new A.U(2,"huit")
B.D=new A.U(3,"menteur")
B.o=new A.U(4,"bataille")
B.z=new A.U(5,"chevaux")
B.A=new A.U(6,"belote")
B.p=new A.U(7,"dame")
B.q=new A.U(8,"rami")
B.B=new A.U(9,"puissance4")
B.P=new A.Y(0,"stack")
B.T=new A.Y(1,"blackLoses")
B.U=new A.Y(2,"keepDrawing")
B.a6=new A.Y(3,"revolution")
B.a7=new A.Y(4,"twoCloses")
B.V=new A.Y(5,"twoLoses")
B.a8=new A.Y(6,"equalSkips")
B.a9=new A.Y(7,"deepWar")
B.E=new A.Y(8,"exactHome")
B.bH=new A.fT(null)
B.bI=new A.fU(null)
B.bJ=s([0,1,-1],t.t)
B.bK=s([0,1,-1,2],t.t)
B.az=s([0,-4,-9,-9],t.w)
B.aA=s([4,4.8,5.2,5.2],t.w)
B.aa=s([2,5,8,11,14,17,15,10,16,20,14,10,22],t.t)
B.aB=s([1,2,2,3],t.t)
B.ab=s([1,2,3,4],t.t)
B.ac=s([1,-1],t.t)
B.bL=s([2,3,4,5],t.t)
B.aC=s([2,4,6,7],t.t)
B.bM=s([3,4,5,6],t.t)
B.aD=s(["robot","cat","ghost","owl","alien","fox","panda","ninja","pirate","wizard","skull"],t.s)
B.k=new A.a3("A",0,"attack")
B.a_=new A.a3("S",1,"swap")
B.aS=new A.a3("R",2,"reverse")
B.Z=new A.a3("B",3,"block")
B.aR=new A.a3("D",4,"domination")
B.O=new A.a3("H",5,"shield")
B.aQ=new A.a3("C",6,"chaos")
B.a0=new A.a3("V",7,"steal")
B.Q=s([B.k,B.a_,B.aS,B.Z,B.aR,B.O,B.aQ,B.a0],A.X("u<a3>"))
B.ad=s([5,4,3,3,2],t.t)
B.aE=s([6,16,30,48],t.t)
B.bN=s([8,4,2,1],t.w)
B.aF=s([0,1,4,16,0],t.t)
B.bO=s(["Nova","Pixel","Orion","Luna","Rico","Maya","Axel","Zephyr","Iris","Kenzo","Jade","Milo","Saphir","Echo","Nyx","Tango","Vega","Oscar","Ruby","Blaze","Yuki","Loki","Alba","Dash"],t.s)
B.aG=s([0.5,0.8,0.95,1],t.w)
B.bP=s([2,3,4,5,6],t.t)
B.b5=new A.a6(0,"storm")
B.b6=new A.a6(1,"reversal")
B.b7=new A.a6(2,"reshuffle")
B.b8=new A.a6(3,"royalTax")
B.b9=new A.a6(4,"revolution")
B.ba=new A.a6(5,"doublePower")
B.bb=new A.a6(6,"silence")
B.bc=new A.a6(7,"rush")
B.bd=new A.a6(8,"gift")
B.bQ=s([B.b5,B.b6,B.b7,B.b8,B.b9,B.ba,B.bb,B.bc,B.bd],A.X("u<a6>"))
B.c4=new A.a5(-1,-1)
B.c3=new A.a5(-1,1)
B.aU=new A.a5(1,-1)
B.aT=new A.a5(1,1)
B.aH=s([B.c4,B.c3,B.aU,B.aT],t.n)
B.F=new A.aC(0,"exchange")
B.h=new A.aC(1,"turn")
B.R=new A.aC(2,"reaction")
B.J=new A.aC(3,"roundEnd")
B.G=new A.aC(4,"gameEnd")
B.aI=s([B.F,B.h,B.R,B.J,B.G],A.X("u<aC>"))
B.bR=s([B.P,B.T,B.U,B.a6,B.a7,B.V,B.a8,B.a9,B.E],A.X("u<Y>"))
B.c1=new A.a5(0,1)
B.c2=new A.a5(1,0)
B.W=s([B.c1,B.c2,B.aT,B.aU],t.n)
B.bS=s([B.a4,B.be,B.ay],A.X("u<aZ>"))
B.bT=s([1,2,3,4,5],t.t)
B.cc=new A.af("r",0,"red")
B.ca=new A.af("b",1,"blue")
B.cb=new A.af("g",2,"green")
B.cd=new A.af("y",3,"yellow")
B.ae=s([B.cc,B.ca,B.cb,B.cd],t.C)
B.aj=new A.b2(0,"lobby")
B.l=new A.b2(1,"playing")
B.S=new A.b2(2,"finished")
B.bU=s([B.aj,B.l,B.S],A.X("u<b2>"))
B.aJ=s([120,-20,20,5,5,20,-20,120,-20,-40,-5,-5,-5,-5,-40,-20,20,-5,15,3,3,15,-5,20,5,-5,3,3,3,3,-5,5,5,-5,3,3,3,3,-5,5,20,-5,15,3,3,15,-5,20,-20,-40,-5,-5,-5,-5,-40,-20,120,-20,20,5,5,20,-20,120],t.t)
B.aK=s([0,1,12,120,1500],t.t)
B.cq=s([1,2,3,4,5,6,7,8,9,10,11,12],t.t)
B.b=s([],t.Y)
B.X=s([],t.u)
B.bV=s([],t.s)
B.K=s([],t.t)
B.r=s([],t.o)
B.aL=s([],t.n)
B.bW=s([!1,!0],t.e)
B.am=new A.b4("X",0,"skip")
B.al=new A.b4("Q",1,"turn")
B.a1=new A.b4("+",2,"plus")
B.ak=new A.b4("*",3,"wild")
B.bX=s([B.am,B.al,B.a1,B.ak],A.X("u<b4>"))
B.bY=s([B.H,B.ao,B.ap,B.aq],A.X("u<aI>"))
B.af=s([7,8,12,13,10,14,9,11],t.t)
B.aM=s([0,1,5,20,0],t.t)
B.aN=s([7,8,9,11,12,13,10,14],t.t)
B.bn=new A.I(B.f,1,"president")
B.bo=new A.I(B.f,2,"colors")
B.bp=new A.I(B.f,3,"extreme")
B.bq=new A.I(B.f,4,"turbo")
B.br=new A.I(B.f,6,"survival")
B.bs=new A.I(B.f,7,"teams")
B.bt=new A.I(B.f,8,"tournament")
B.bu=new A.I(B.f,9,"custom")
B.bg=new A.I(B.m,10,"quinze")
B.bv=new A.I(B.C,11,"pres")
B.bw=new A.I(B.y,12,"huit")
B.bx=new A.I(B.D,13,"menteur")
B.by=new A.I(B.o,14,"bataille")
B.bz=new A.I(B.z,15,"chevaux")
B.bA=new A.I(B.A,16,"belote")
B.bB=new A.I(B.p,17,"dame")
B.bC=new A.I(B.q,18,"rami")
B.bD=new A.I(B.B,19,"puissance4")
B.bh=new A.I(B.u,20,"dames")
B.bi=new A.I(B.v,21,"reversi")
B.bj=new A.I(B.w,22,"morpion")
B.bk=new A.I(B.n,23,"navale")
B.bl=new A.I(B.x,24,"yams")
B.bZ=s([B.bm,B.bn,B.bo,B.bp,B.bq,B.a5,B.br,B.bs,B.bt,B.bu,B.bg,B.bv,B.bw,B.bx,B.by,B.bz,B.bA,B.bB,B.bC,B.bD,B.bh,B.bi,B.bj,B.bk,B.bl],A.X("u<I>"))
B.ag=s([3,2,4,1,5,0,6],t.t)
B.c_=s([4,4,4,4,6,6,8,8,15],t.t)
B.N=new A.an("s",0,"spade")
B.M=new A.an("h",1,"heart")
B.ai=new A.an("c",2,"club")
B.aO=new A.an("d",3,"diamond")
B.I=s([B.N,B.M,B.ai,B.aO],A.X("u<an>"))
B.cr=new A.bf([B.k,4,B.a_,4,B.aS,4,B.Z,4,B.aR,4,B.O,4,B.aQ,4,B.a0,4],A.X("bf<a3,c>"))
B.c9=new A.aN([B.P,B.T,B.U],t.A)
B.c6=new A.aN([B.a6,B.a7,B.V,B.a8],t.A)
B.c8=new A.aN([B.P,B.U],t.A)
B.Y={}
B.t=new A.aL(B.Y,0,A.X("aL<Y>"))
B.c5=new A.aN([B.a9],t.A)
B.c7=new A.aN([B.E],t.A)
B.c0=new A.bf([B.m,B.c9,B.C,B.c6,B.y,B.c8,B.D,B.t,B.o,B.c5,B.z,B.c7,B.A,B.t,B.p,B.t,B.q,B.t,B.B,B.t,B.u,B.t,B.v,B.t,B.w,B.t,B.n,B.t,B.x,B.t,B.f,B.t],A.X("bf<U,b3<Y>>"))
B.L=new A.c7(B.Y,[],A.X("c7<@,@>"))
B.cs=new A.aL(B.Y,0,A.X("aL<a6>"))
B.d=new A.aL(B.Y,0,A.X("aL<c>"))
B.ce=A.aA("p6")
B.cf=A.aA("kI")
B.cg=A.aA("mw")
B.ch=A.aA("mx")
B.ci=A.aA("mL")
B.cj=A.aA("mM")
B.ck=A.aA("mN")
B.cl=A.aA("F")
B.cm=A.aA("nb")
B.cn=A.aA("nc")
B.co=A.aA("nd")
B.cp=A.aA("ne")})();(function staticFields(){$.iI=null
$.ap=A.b([],t.J)
$.kZ=null
$.kG=null
$.kF=null
$.lJ=null
$.lC=null
$.lP=null
$.jh=null
$.jn=null
$.kk=null
$.iM=A.b([],A.X("u<k<F>?>"))
$.bW=null
$.cV=null
$.cW=null
$.kc=!1
$.bt=B.a3
$.kM=A.D(t.N,t.U)})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"p8","lS",()=>A.ji("_$dart_dartClosure"))
s($,"p7","kt",()=>A.ji("_$dart_dartClosure_dartJSInterop"))
s($,"pp","m4",()=>A.b([new J.dl()],A.X("u<cv>")))
s($,"pc","lU",()=>A.aT(A.ix({
toString:function(){return"$receiver$"}})))
s($,"pd","lV",()=>A.aT(A.ix({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"pe","lW",()=>A.aT(A.ix(null)))
s($,"pf","lX",()=>A.aT(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"pi","m_",()=>A.aT(A.ix(void 0)))
s($,"pj","m0",()=>A.aT(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"ph","lZ",()=>A.aT(A.l8(null)))
s($,"pg","lY",()=>A.aT(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"pl","m2",()=>A.aT(A.l8(void 0)))
s($,"pk","m1",()=>A.aT(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"pm","ku",()=>A.nf())
s($,"pn","d0",()=>A.ko(B.cl))
s($,"pa","lT",()=>{var r=new A.e_(new DataView(new ArrayBuffer(8)))
r.dW()
return r})
s($,"po","m3",()=>A.l1("\\b(connard|connasse|salope|pute|encul[\xe9e]s?|batard|b[\xe2a]tard|fdp|ntm|pd|n[\xe9e]gre|fuck\\w*|bitch|nigg\\w+|faggot|cunt|whore)\\b",!1,!0))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.bn,SharedArrayBuffer:A.bn,ArrayBufferView:A.co,DataView:A.cl,Float32Array:A.dv,Float64Array:A.dw,Int16Array:A.dx,Int32Array:A.dy,Int8Array:A.dz,Uint16Array:A.dA,Uint32Array:A.dB,Uint8ClampedArray:A.cp,CanvasPixelArray:A.cp,Uint8Array:A.dC})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.bN.$nativeSuperclassTag="ArrayBufferView"
A.cJ.$nativeSuperclassTag="ArrayBufferView"
A.cK.$nativeSuperclassTag="ArrayBufferView"
A.cm.$nativeSuperclassTag="ArrayBufferView"
A.cL.$nativeSuperclassTag="ArrayBufferView"
A.cM.$nativeSuperclassTag="ArrayBufferView"
A.cn.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$2$0=function(){return this()}
Function.prototype.$1$0=function(){return this()}
Function.prototype.$1$2=function(a,b){return this(a,b)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.oO
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()