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
if(a[b]!==s){A.nH(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.b(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.jo(b)
return new s(c,this)}:function(){if(s===null)s=A.jo(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.jo(a).prototype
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
ju(a,b,c,d){return{i:a,p:b,e:c,x:d}},
iG(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.js==null){A.nr()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.i(A.k9("Return interceptor for "+A.w(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.i3
if(o==null)o=$.i3=A.iF(n)
p=q[o]}if(p!=null)return p
p=A.nw(a)
if(p!=null)return p
if(typeof a=="function")return B.bh
s=Object.getPrototypeOf(a)
if(s==null)return B.az
if(s===Object.prototype)return B.az
if(typeof q=="function"){o=$.i3
if(o==null)o=$.i3=A.iF(n)
Object.defineProperty(q,o,{value:B.aa,enumerable:false,writable:true,configurable:true})
return B.aa}return B.aa},
jN(a,b){if(a<0||a>4294967295)throw A.i(A.aS(a,0,4294967295,"length",null))
return J.lE(new Array(a),b)},
jO(a,b){if(a<0)throw A.i(A.bT("Length must be a non-negative integer: "+a))
return A.b(new Array(a),b.i("r<0>"))},
j7(a,b){if(a<0)throw A.i(A.bT("Length must be a non-negative integer: "+a))
return A.b(new Array(a),b.i("r<0>"))},
lE(a,b){var s=A.b(a,b.i("r<0>"))
s.$flags=1
return s},
lF(a,b){var s=t.e8
return J.ax(s.a(a),s.a(b))},
jP(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
lG(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.jP(r))break;++b}return b},
lH(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.jP(q))break}return b},
aZ(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.c0.prototype
return J.d3.prototype}if(typeof a=="string")return J.b9.prototype
if(a==null)return J.c1.prototype
if(typeof a=="boolean")return J.d2.prototype
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aF.prototype
if(typeof a=="symbol")return J.bx.prototype
if(typeof a=="bigint")return J.bw.prototype
return a}if(a instanceof A.D)return a
return J.iG(a)},
a8(a){if(typeof a=="string")return J.b9.prototype
if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aF.prototype
if(typeof a=="symbol")return J.bx.prototype
if(typeof a=="bigint")return J.bw.prototype
return a}if(a instanceof A.D)return a
return J.iG(a)},
bm(a){if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aF.prototype
if(typeof a=="symbol")return J.bx.prototype
if(typeof a=="bigint")return J.bw.prototype
return a}if(a instanceof A.D)return a
return J.iG(a)},
nl(a){if(typeof a=="number")return J.bv.prototype
if(typeof a=="string")return J.b9.prototype
if(a==null)return a
if(!(a instanceof A.D))return J.bF.prototype
return a},
nm(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.aF.prototype
if(typeof a=="symbol")return J.bx.prototype
if(typeof a=="bigint")return J.bw.prototype
return a}if(a instanceof A.D)return a
return J.iG(a)},
M(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aZ(a).a1(a,b)},
j0(a,b,c){return J.bm(a).k(a,b,c)},
l3(a,b){return J.bm(a).E(a,b)},
jA(a,b,c){return J.nm(a).d_(a,b,c)},
ax(a,b){return J.nl(a).H(a,b)},
jB(a,b){return J.a8(a).t(a,b)},
j1(a,b){return J.bm(a).M(a,b)},
j2(a,b){return J.bm(a).a4(a,b)},
l4(a,b,c,d){return J.bm(a).a_(a,b,c,d)},
ay(a){return J.bm(a).gm(a)},
H(a){return J.aZ(a).gK(a)},
aN(a){return J.a8(a).gC(a)},
jC(a){return J.a8(a).gd7(a)},
ah(a){return J.bm(a).gv(a)},
b_(a){return J.a8(a).gl(a)},
l5(a){return J.aZ(a).gP(a)},
jD(a,b){return J.bm(a).V(a,b)},
b0(a){return J.aZ(a).p(a)},
d_:function d_(){},
d2:function d2(){},
c1:function c1(){},
c2:function c2(){},
aQ:function aQ(){},
di:function di(){},
bF:function bF(){},
aF:function aF(){},
bw:function bw(){},
bx:function bx(){},
r:function r(a){this.$ti=a},
d1:function d1(){},
fi:function fi(a){this.$ti=a},
b1:function b1(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bv:function bv(){},
c0:function c0(){},
d3:function d3(){},
b9:function b9(){}},A={j8:function j8(){},
lb(a,b,c){if(t.gw.b(a))return new A.ct(a,b.i("@<0>").L(c).i("ct<1,2>"))
return new A.b2(a,b.i("@<0>").L(c).i("b2<1,2>"))},
jS(a){return new A.by("Field '"+a+"' has been assigned during initialization.")},
lJ(a){return new A.by("Field '"+a+"' has not been initialized.")},
lI(a){return new A.by("Field '"+a+"' has already been initialized.")},
T(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
ds(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
aY(a,b,c){return a},
jt(a){var s,r
for(s=$.ag.length,r=0;r<s;++r)if(a===$.ag[r])return!0
return!1},
bE(a,b,c,d){A.dm(b,"start")
if(c!=null){A.dm(c,"end")
if(b>c)A.cL(A.aS(b,0,c,"start",null))}return new A.cl(a,b,c,d.i("cl<0>"))},
ly(a,b,c){return new A.bY(a,b,c.i("bY<0>"))},
as(){return new A.bC("No element")},
lC(){return new A.bC("Too few elements")},
bH:function bH(){},
bV:function bV(a,b){this.a=a
this.$ti=b},
b2:function b2(a,b){this.a=a
this.$ti=b},
ct:function ct(a,b){this.a=a
this.$ti=b},
b3:function b3(a,b){this.a=a
this.$ti=b},
ee:function ee(a,b){this.a=a
this.b=b},
by:function by(a){this.a=a},
hN:function hN(){},
t:function t(){},
K:function K(){},
cl:function cl(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bc:function bc(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bd:function bd(a,b,c){this.a=a
this.b=b
this.$ti=c},
b5:function b5(a,b,c){this.a=a
this.b=b
this.$ti=c},
c7:function c7(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
y:function y(a,b,c){this.a=a
this.b=b
this.$ti=c},
n:function n(a,b,c){this.a=a
this.b=b
this.$ti=c},
Z:function Z(a,b,c){this.a=a
this.b=b
this.$ti=c},
co:function co(a,b,c){this.a=a
this.b=b
this.$ti=c},
bh:function bh(a,b,c){var _=this
_.a=a
_.b=b
_.c=!1
_.$ti=c},
c_:function c_(a,b,c){this.a=a
this.b=b
this.$ti=c},
bY:function bY(a,b,c){this.a=a
this.b=b
this.$ti=c},
b8:function b8(a,b,c){var _=this
_.a=a
_.b=b
_.c=-1
_.$ti=c},
a3:function a3(){},
bg:function bg(a,b){this.a=a
this.$ti=b},
lh(){throw A.i(A.bG("Cannot modify constant Set"))},
kP(a){var s=A.kO(a)
if(s!=null)return s
return"minified:"+a},
o5(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
w(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.b0(a)
return s},
cg(a){var s,r=$.jZ
if(r==null)r=$.jZ=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
lT(a,b){var s,r,q,p,o,n=null,m=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(m==null)return n
if(3>=m.length)return A.a(m,3)
s=m[3]
if(b==null){if(s!=null)return parseInt(a,10)
if(m[2]!=null)return parseInt(a,16)
return n}if(b<2||b>36)throw A.i(A.aS(b,2,36,"radix",n))
if(b===10&&s!=null)return parseInt(a,10)
if(b<10||s==null){r=b<=10?47+b:86+b
q=m[1]
for(p=q.length,o=0;o<p;++o)if((q.charCodeAt(o)|32)>r)return n}return parseInt(a,b)},
dk(a){var s,r,q,p
if(a instanceof A.D)return A.a7(A.aq(a),null)
s=J.aZ(a)
if(s===B.bg||s===B.bi||t.ak.b(a)){r=B.af(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.a7(A.aq(a),null)},
k_(a){var s,r,q
if(a==null||typeof a=="number"||A.jk(a))return J.b0(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.a2)return a.p(0)
if(a instanceof A.aw)return a.cW(!0)
s=$.l2()
for(r=0;r<1;++r){q=s[r].eZ(a)
if(q!=null)return q}return"Instance of '"+A.dk(a)+"'"},
a0(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.d.cQ(s,10)|55296)>>>0,s&1023|56320)}throw A.i(A.aS(a,0,1114111,null,null))},
bn(a){throw A.i(A.kD(a))},
a(a,b){if(a==null)J.b_(a)
throw A.i(A.iD(a,b))},
iD(a,b){var s,r="index"
if(!A.aL(b))return new A.az(!0,b,r,null)
s=J.b_(a)
if(b<0||b>=s)return A.fh(b,s,a,r)
return A.k1(b,r)},
kD(a){return new A.az(!0,a,null,null)},
i(a){return A.L(a,new Error())},
L(a,b){var s
if(a==null)a=new A.cq()
b.dartException=a
s=A.nK
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
nK(){return J.b0(this.dartException)},
cL(a,b){throw A.L(a,b==null?new Error():b)},
W(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.cL(A.mB(a,b,c),s)},
mB(a,b,c){var s,r,q,p,o,n,m,l,k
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
return new A.cr("'"+s+"': Cannot "+o+" "+l+k+n)},
f(a){throw A.i(A.I(a))},
aJ(a){var s,r,q,p,o,n
a=A.nC(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.b([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.hU(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
hV(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
k8(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
j9(a,b){var s=b==null,r=s?null:b.method
return new A.d5(a,r,s?null:b.receiver)},
j_(a){if(a==null)return new A.h4(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.bq(a,a.dartException)
return A.n9(a)},
bq(a,b){if(t.bU.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
n9(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.d.cQ(r,16)&8191)===10)switch(q){case 438:return A.bq(a,A.j9(A.w(s)+" (Error "+q+")",null))
case 445:case 5007:A.w(s)
return A.bq(a,new A.cf())}}if(a instanceof TypeError){p=$.kS()
o=$.kT()
n=$.kU()
m=$.kV()
l=$.kY()
k=$.kZ()
j=$.kX()
$.kW()
i=$.l0()
h=$.l_()
g=p.ae(s)
if(g!=null)return A.bq(a,A.j9(A.u(s),g))
else{g=o.ae(s)
if(g!=null){g.method="call"
return A.bq(a,A.j9(A.u(s),g))}else if(n.ae(s)!=null||m.ae(s)!=null||l.ae(s)!=null||k.ae(s)!=null||j.ae(s)!=null||m.ae(s)!=null||i.ae(s)!=null||h.ae(s)!=null){A.u(s)
return A.bq(a,new A.cf())}}return A.bq(a,new A.dw(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.ck()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.bq(a,new A.az(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.ck()
return a},
kJ(a){var s
if(a==null)return new A.cA(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.cA(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
jv(a){if(a==null)return J.H(a)
if(typeof a=="object")return A.cg(a)
return J.H(a)},
ne(a){if(typeof a=="number")return B.m.gK(a)
if(a instanceof A.dJ)return A.cg(a)
if(a instanceof A.aw)return a.gK(a)
return A.jv(a)},
kH(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.k(0,a[s],a[r])}return b},
nk(a,b){var s,r=a.length
for(s=0;s<r;++s)b.j(0,a[s])
return b},
mL(a,b,c,d,e,f){t.Z.a(a)
switch(A.d(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.i(new A.i2("Unsupported number of arguments for wrapped closure"))},
cI(a,b){var s=a.$identity
if(!!s)return s
s=A.nf(a,b)
a.$identity=s
return s},
nf(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.mL)},
lg(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.dr().constructor.prototype):Object.create(new A.br(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.jJ(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.lc(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.jJ(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
lc(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.i("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.l9)}throw A.i("Error in functionType of tearoff")},
ld(a,b,c,d){var s=A.jH
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
jJ(a,b,c,d){if(c)return A.lf(a,b,d)
return A.ld(b.length,d,a,b)},
le(a,b,c,d){var s=A.jH,r=A.la
switch(b?-1:a){case 0:throw A.i(new A.dq("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
lf(a,b,c){var s,r
if($.jF==null)$.jF=A.jE("interceptor")
if($.jG==null)$.jG=A.jE("receiver")
s=b.length
r=A.le(s,c,a,b)
return r},
jo(a){return A.lg(a)},
l9(a,b){return A.cF(v.typeUniverse,A.aq(a.a),b)},
jH(a){return a.a},
la(a){return a.b},
jE(a){var s,r,q,p=new A.br("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.i(A.bT("Field name "+a+" not found."))},
iF(a){return v.getIsolateTag(a)},
o4(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
nw(a){var s,r,q,p,o,n=A.u($.kI.$1(a)),m=$.iE[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.iK[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.dK($.kC.$2(a,n))
if(q!=null){m=$.iE[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.iK[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.iS(s)
$.iE[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.iK[n]=s
return s}if(p==="-"){o=A.iS(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.kM(a,s)
if(p==="*")throw A.i(A.k9(n))
if(v.leafTags[n]===true){o=A.iS(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.kM(a,s)},
kM(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.ju(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
iS(a){return J.ju(a,!1,null,!!a.$iaa)},
ny(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.iS(s)
else return J.ju(s,c,null,null)},
nr(){if(!0===$.js)return
$.js=!0
A.ns()},
ns(){var s,r,q,p,o,n,m,l
$.iE=Object.create(null)
$.iK=Object.create(null)
A.nq()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.kN.$1(o)
if(n!=null){m=A.ny(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
nq(){var s,r,q,p,o,n,m=B.aD()
m=A.bO(B.aE,A.bO(B.aF,A.bO(B.ag,A.bO(B.ag,A.bO(B.aG,A.bO(B.aH,A.bO(B.aI(B.af),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.kI=new A.iH(p)
$.kC=new A.iI(o)
$.kN=new A.iJ(n)},
bO(a,b){return a(b)||b},
nh(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
jQ(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.i(A.bZ("Illegal RegExp pattern ("+String(o)+")",a))},
ni(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
nC(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
nG(a,b,c){var s,r=b.gcv()
r.lastIndex=0
s=a.replace(r,A.ni(c))
return s},
mY(a){var s=a.h(0,0)
s.toString
return s},
kB(a){return a},
nF(a,b,c,d){var s,r,q,p,o,n,m
if(c==null)c=A.mX()
for(s=b.en(0,a),s=new A.cs(s.a,s.b,s.c),r=t.D,q=0,p="";s.n();){o=s.d
if(o==null)o=r.a(o)
n=o.b
m=n.index
p=p+A.w(A.kB(B.e.a2(a,q,m)))+A.w(c.$1(o))
q=m+n[0].length}s=p+A.w(A.kB(B.e.aS(a,q)))
return s.charCodeAt(0)==0?s:s},
af:function af(a,b){this.a=a
this.b=b},
bK:function bK(a,b,c){this.a=a
this.b=b
this.c=c},
bs:function bs(){},
bW:function bW(a,b,c){this.a=a
this.b=b
this.$ti=c},
cu:function cu(a,b){this.a=a
this.$ti=b},
aK:function aK(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
b7:function b7(a,b){this.a=a
this.$ti=b},
bt:function bt(){},
aC:function aC(a,b,c){this.a=a
this.b=b
this.$ti=c},
aE:function aE(a,b){this.a=a
this.$ti=b},
cZ:function cZ(){},
bu:function bu(a,b){this.a=a
this.$ti=b},
cj:function cj(){},
hU:function hU(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
cf:function cf(){},
d5:function d5(a,b,c){this.a=a
this.b=b
this.c=c},
dw:function dw(a){this.a=a},
h4:function h4(a){this.a=a},
cA:function cA(a){this.a=a
this.b=null},
a2:function a2(){},
cS:function cS(){},
cT:function cT(){},
dt:function dt(){},
dr:function dr(){},
br:function br(a,b){this.a=a
this.b=b},
dq:function dq(a){this.a=a},
aG:function aG(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
fj:function fj(a){this.a=a},
fn:function fn(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
ab:function ab(a,b){this.a=a
this.$ti=b},
c6:function c6(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
ac:function ac(a,b){this.a=a
this.$ti=b},
bb:function bb(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
c4:function c4(a,b){this.a=a
this.$ti=b},
c5:function c5(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
ba:function ba(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
iH:function iH(a){this.a=a},
iI:function iI(a){this.a=a},
iJ:function iJ(a){this.a=a},
aw:function aw(){},
bI:function bI(){},
bJ:function bJ(){},
d4:function d4(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
dH:function dH(a){this.b=a},
dx:function dx(a,b,c){this.a=a
this.b=b
this.c=c},
cs:function cs(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
lL(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
kt(a,b,c){if(a>>>0!==a||a>=c)throw A.i(A.iD(b,a))},
be:function be(){},
cc:function cc(){},
id:function id(a){this.a=a},
c9:function c9(){},
bz:function bz(){},
ca:function ca(){},
cb:function cb(){},
d9:function d9(){},
da:function da(){},
db:function db(){},
dc:function dc(){},
dd:function dd(){},
de:function de(){},
df:function df(){},
cd:function cd(){},
dg:function dg(){},
cv:function cv(){},
cw:function cw(){},
cx:function cx(){},
cy:function cy(){},
jf(a,b){var s=b.c
return s==null?b.c=A.cD(a,"jK",[b.x]):s},
k4(a){var s=a.w
if(s===6||s===7)return A.k4(a.x)
return s===11||s===12},
lX(a){return a.as},
V(a){return A.ic(v.typeUniverse,a,!1)},
nu(a,b){var s,r,q,p,o
if(a==null)return null
s=b.y
r=a.Q
if(r==null)r=a.Q=new Map()
q=b.as
p=r.get(q)
if(p!=null)return p
o=A.aX(v.typeUniverse,a.x,s,0)
r.set(q,o)
return o},
aX(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.aX(a1,s,a3,a4)
if(r===s)return a2
return A.ki(a1,r,!0)
case 7:s=a2.x
r=A.aX(a1,s,a3,a4)
if(r===s)return a2
return A.kh(a1,r,!0)
case 8:q=a2.y
p=A.bN(a1,q,a3,a4)
if(p===q)return a2
return A.cD(a1,a2.x,p)
case 9:o=a2.x
n=A.aX(a1,o,a3,a4)
m=a2.y
l=A.bN(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.jh(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.bN(a1,j,a3,a4)
if(i===j)return a2
return A.kj(a1,k,i)
case 11:h=a2.x
g=A.aX(a1,h,a3,a4)
f=a2.y
e=A.n6(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.kg(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.bN(a1,d,a3,a4)
o=a2.x
n=A.aX(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.ji(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.i(A.cO("Attempted to substitute unexpected RTI kind "+a0))}},
bN(a,b,c,d){var s,r,q,p,o=b.length,n=A.ie(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.aX(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
n7(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.ie(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.aX(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
n6(a,b,c,d){var s,r=b.a,q=A.bN(a,r,c,d),p=b.b,o=A.bN(a,p,c,d),n=b.c,m=A.n7(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.dB()
s.a=q
s.b=o
s.c=m
return s},
b(a,b){a[v.arrayRti]=b
return a},
iB(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.no(s)
return a.$S()}return null},
nt(a,b){var s
if(A.k4(b))if(a instanceof A.a2){s=A.iB(a)
if(s!=null)return s}return A.aq(a)},
aq(a){if(a instanceof A.D)return A.v(a)
if(Array.isArray(a))return A.j(a)
return A.jj(J.aZ(a))},
j(a){var s=a[v.arrayRti],r=t.b
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
v(a){var s=a.$ti
return s!=null?s:A.jj(a)},
jj(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.mJ(a,s)},
mJ(a,b){var s=a instanceof A.a2?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.ms(v.typeUniverse,s.name)
b.$ccache=r
return r},
no(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.ic(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
nn(a){return A.aM(A.v(a))},
jq(a){var s=A.iB(a)
return A.aM(s==null?A.aq(a):s)},
jm(a){var s
if(a instanceof A.aw)return A.nj(a.$r,a.bG())
s=a instanceof A.a2?A.iB(a):null
if(s!=null)return s
if(t.dm.b(a))return J.l5(a).a
if(Array.isArray(a))return A.j(a)
return A.aq(a)},
aM(a){var s=a.r
return s==null?a.r=new A.dJ(a):s},
nj(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
if(0>=p)return A.a(q,0)
s=A.cF(v.typeUniverse,A.jm(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return A.a(q,r)
s=A.kl(v.typeUniverse,s,A.jm(q[r]))}return A.cF(v.typeUniverse,s,a)},
ar(a){return A.aM(A.ic(v.typeUniverse,a,!1))},
mI(a){var s=this
s.b=A.n4(s)
return s.b(a)},
n4(a){var s,r,q,p,o
if(a===t.K)return A.mR
if(A.bo(a))return A.mV
s=a.w
if(s===6)return A.mG
if(s===1)return A.kz
if(s===7)return A.mM
r=A.n3(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.bo)){a.f="$i"+q
if(q==="p")return A.mP
if(a===t.o)return A.mO
return A.mU}}else if(s===10){p=A.nh(a.x,a.y)
o=p==null?A.kz:p
return o==null?A.ih(o):o}return A.mE},
n3(a){if(a.w===8){if(a===t.S)return A.aL
if(a===t.i||a===t.H)return A.mQ
if(a===t.N)return A.mT
if(a===t.y)return A.jk}return null},
mH(a){var s=this,r=A.mD
if(A.bo(s))r=A.mw
else if(s===t.K)r=A.ih
else if(A.bR(s)){r=A.mF
if(s===t.h6)r=A.a9
else if(s===t.dk)r=A.dK
else if(s===t.fQ)r=A.ko
else if(s===t.cg)r=A.kr
else if(s===t.cD)r=A.mu
else if(s===t.an)r=A.mv}else if(s===t.S)r=A.d
else if(s===t.N)r=A.u
else if(s===t.y)r=A.U
else if(s===t.H)r=A.kq
else if(s===t.i)r=A.kp
else if(s===t.o)r=A.ig
s.a=r
return s.a(a)},
mE(a){var s=this
if(a==null)return A.bR(s)
return A.kK(v.typeUniverse,A.nt(a,s),s)},
mG(a){if(a==null)return!0
return this.x.b(a)},
mU(a){var s,r=this
if(a==null)return A.bR(r)
s=r.f
if(a instanceof A.D)return!!a[s]
return!!J.aZ(a)[s]},
mP(a){var s,r=this
if(a==null)return A.bR(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.D)return!!a[s]
return!!J.aZ(a)[s]},
mO(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.D)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
ky(a){if(typeof a=="object"){if(a instanceof A.D)return t.o.b(a)
return!0}if(typeof a=="function")return!0
return!1},
mD(a){var s=this
if(a==null){if(A.bR(s))return a}else if(s.b(a))return a
throw A.L(A.kv(a,s),new Error())},
mF(a){var s=this
if(a==null||s.b(a))return a
throw A.L(A.kv(a,s),new Error())},
kv(a,b){return new A.bL("TypeError: "+A.ka(a,A.a7(b,null)))},
nd(a,b,c,d){if(A.kK(v.typeUniverse,a,b))return a
throw A.L(A.mk("The type argument '"+A.a7(a,null)+"' is not a subtype of the type variable bound '"+A.a7(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
ka(a,b){return A.cX(a)+": type '"+A.a7(A.jm(a),null)+"' is not a subtype of type '"+b+"'"},
mk(a){return new A.bL("TypeError: "+a)},
ak(a,b){return new A.bL("TypeError: "+A.ka(a,b))},
mM(a){var s=this
return s.x.b(a)||A.jf(v.typeUniverse,s).b(a)},
mR(a){return a!=null},
ih(a){if(a!=null)return a
throw A.L(A.ak(a,"Object"),new Error())},
mV(a){return!0},
mw(a){return a},
kz(a){return!1},
jk(a){return!0===a||!1===a},
U(a){if(!0===a)return!0
if(!1===a)return!1
throw A.L(A.ak(a,"bool"),new Error())},
ko(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.L(A.ak(a,"bool?"),new Error())},
kp(a){if(typeof a=="number")return a
throw A.L(A.ak(a,"double"),new Error())},
mu(a){if(typeof a=="number")return a
if(a==null)return a
throw A.L(A.ak(a,"double?"),new Error())},
aL(a){return typeof a=="number"&&Math.floor(a)===a},
d(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.L(A.ak(a,"int"),new Error())},
a9(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.L(A.ak(a,"int?"),new Error())},
mQ(a){return typeof a=="number"},
kq(a){if(typeof a=="number")return a
throw A.L(A.ak(a,"num"),new Error())},
kr(a){if(typeof a=="number")return a
if(a==null)return a
throw A.L(A.ak(a,"num?"),new Error())},
mT(a){return typeof a=="string"},
u(a){if(typeof a=="string")return a
throw A.L(A.ak(a,"String"),new Error())},
dK(a){if(typeof a=="string")return a
if(a==null)return a
throw A.L(A.ak(a,"String?"),new Error())},
ig(a){if(A.ky(a))return a
throw A.L(A.ak(a,"JSObject"),new Error())},
mv(a){if(a==null)return a
if(A.ky(a))return a
throw A.L(A.ak(a,"JSObject?"),new Error())},
kA(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.a7(a[q],b)
return s},
n0(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.kA(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.a7(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
kw(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.b([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.a.j(a4,"T"+(r+q))
for(p=t.Q,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.a7(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.a7(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.a7(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.a7(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.a7(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
a7(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.a7(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.a7(a.x,b)+">"
if(l===8){p=A.n8(a.x)
o=a.y
return o.length>0?p+("<"+A.kA(o,b)+">"):p}if(l===10)return A.n0(a,b)
if(l===11)return A.kw(a,b,null)
if(l===12)return A.kw(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
n8(a){var s=A.kO(a)
if(s!=null)return s
return"minified:"+a},
mt(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
ms(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.ic(a,b,!1)
else if(typeof m=="number"){s=m
r=A.cE(a,5,"#")
q=A.ie(s)
for(p=0;p<s;++p)q[p]=r
o=A.cD(a,b,q)
n[b]=o
return o}else return m},
mr(a,b){return A.km(a.tR,b)},
mq(a,b){return A.km(a.eT,b)},
ic(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.kk(a,null,b,!1)
r.set(b,s)
return s},
cF(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.kk(a,b,c,!0)
q.set(c,r)
return r},
kl(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.jh(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
kk(a,b,c,d){return A.mg(A.ma(a,b,c,d))},
aW(a,b){b.a=A.mH
b.b=A.mI
return b},
cE(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.ao(null,null)
s.w=b
s.as=c
r=A.aW(a,s)
a.eC.set(c,r)
return r},
ki(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.mo(a,b,r,c)
a.eC.set(r,s)
return s},
mo(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.bo(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.bR(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.ao(null,null)
q.w=6
q.x=b
q.as=c
return A.aW(a,q)},
kh(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.mm(a,b,r,c)
a.eC.set(r,s)
return s},
mm(a,b,c,d){var s,r
if(d){s=b.w
if(A.bo(b)||b===t.K)return b
else if(s===1)return A.cD(a,"jK",[b])
else if(b===t.P||b===t.T)return t.eH}r=new A.ao(null,null)
r.w=7
r.x=b
r.as=c
return A.aW(a,r)},
mp(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.ao(null,null)
s.w=13
s.x=b
s.as=q
r=A.aW(a,s)
a.eC.set(q,r)
return r},
cC(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
ml(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
cD(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.cC(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.ao(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.aW(a,r)
a.eC.set(p,q)
return q},
jh(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.cC(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.ao(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.aW(a,o)
a.eC.set(q,n)
return n},
kj(a,b,c){var s,r,q="+"+(b+"("+A.cC(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.ao(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.aW(a,s)
a.eC.set(q,r)
return r},
kg(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.cC(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.cC(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.ml(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.ao(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.aW(a,p)
a.eC.set(r,o)
return o},
ji(a,b,c,d){var s,r=b.as+("<"+A.cC(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.mn(a,b,c,r,d)
a.eC.set(r,s)
return s},
mn(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.ie(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.aX(a,b,r,0)
m=A.bN(a,c,r,0)
return A.ji(a,n,m,c!==m)}}l=new A.ao(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.aW(a,l)},
ma(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
mg(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.mc(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.kd(a,r,l,k,!1)
else if(q===46)r=A.kd(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.bk(a.u,a.e,k.pop()))
break
case 94:k.push(A.mp(a.u,k.pop()))
break
case 35:k.push(A.cE(a.u,5,"#"))
break
case 64:k.push(A.cE(a.u,2,"@"))
break
case 126:k.push(A.cE(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.me(a,k)
break
case 38:A.md(a,k)
break
case 63:p=a.u
k.push(A.ki(p,A.bk(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.kh(p,A.bk(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.mb(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.ke(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.mh(a.u,a.e,o)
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
return A.bk(a.u,a.e,m)},
mc(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
kd(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.mt(s,o.x)[p]
if(n==null)A.cL('No "'+p+'" in "'+A.lX(o)+'"')
d.push(A.cF(s,o,n))}else d.push(p)
return m},
me(a,b){var s,r=a.u,q=A.kc(a,b),p=b.pop()
if(typeof p=="string")b.push(A.cD(r,p,q))
else{s=A.bk(r,a.e,p)
switch(s.w){case 11:b.push(A.ji(r,s,q,a.n))
break
default:b.push(A.jh(r,s,q))
break}}},
mb(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.kc(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.bk(p,a.e,o)
q=new A.dB()
q.a=s
q.b=n
q.c=m
b.push(A.kg(p,r,q))
return
case-4:b.push(A.kj(p,b.pop(),s))
return
default:throw A.i(A.cO("Unexpected state under `()`: "+A.w(o)))}},
md(a,b){var s=b.pop()
if(0===s){b.push(A.cE(a.u,1,"0&"))
return}if(1===s){b.push(A.cE(a.u,4,"1&"))
return}throw A.i(A.cO("Unexpected extended operation "+A.w(s)))},
kc(a,b){var s=b.splice(a.p)
A.ke(a.u,a.e,s)
a.p=b.pop()
return s},
bk(a,b,c){if(typeof c=="string")return A.cD(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.mf(a,b,c)}else return c},
ke(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.bk(a,b,c[s])},
mh(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.bk(a,b,c[s])},
mf(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.i(A.cO("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.i(A.cO("Bad index "+c+" for "+b.p(0)))},
kK(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.Q(a,b,null,c,null)
r.set(c,s)}return s},
Q(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.bo(d))return!0
s=b.w
if(s===4)return!0
if(A.bo(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.Q(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.Q(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.Q(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.Q(a,b.x,c,d,e))return!1
return A.Q(a,A.jf(a,b),c,d,e)}if(s===6)return A.Q(a,p,c,d,e)&&A.Q(a,b.x,c,d,e)
if(q===7){if(A.Q(a,b,c,d.x,e))return!0
return A.Q(a,b,c,A.jf(a,d),e)}if(q===6)return A.Q(a,b,c,p,e)||A.Q(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.gT)return!0
if(q===12){if(b===t.W)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.Q(a,j,c,i,e)||!A.Q(a,i,e,j,c))return!1}return A.kx(a,b.x,c,d.x,e)}if(q===11){if(b===t.W)return!0
if(p)return!1
return A.kx(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.mN(a,b,c,d,e)}if(o&&q===10)return A.mS(a,b,c,d,e)
return!1},
kx(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.Q(a3,a4.x,a5,a6.x,a7))return!1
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
if(!A.Q(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.Q(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.Q(a3,k[h],a7,g,a5))return!1}f=s.c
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
if(!A.Q(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
mN(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.cF(a,b,r[o])
return A.kn(a,p,null,c,d.y,e)}return A.kn(a,b.y,null,c,d.y,e)},
kn(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.Q(a,b[s],d,e[s],f))return!1
return!0},
mS(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.Q(a,r[s],c,q[s],e))return!1
return!0},
bR(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.bo(a))if(s!==6)r=s===7&&A.bR(a.x)
return r},
bo(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.Q},
km(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
ie(a){return a>0?new Array(a):v.typeUniverse.sEA},
ao:function ao(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
dB:function dB(){this.c=this.b=this.a=null},
dJ:function dJ(a){this.a=a},
dA:function dA(){},
bL:function bL(a){this.a=a},
m4(){var s,r,q
if(self.scheduleImmediate!=null)return A.na()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.cI(new A.i_(s),1)).observe(r,{childList:true})
return new A.hZ(s,r,q)}else if(self.setImmediate!=null)return A.nb()
return A.nc()},
m5(a){self.scheduleImmediate(A.cI(new A.i0(t.M.a(a)),0))},
m6(a){self.setImmediate(A.cI(new A.i1(t.M.a(a)),0))},
m7(a){t.M.a(a)
A.mi(0,a)},
mi(a,b){var s=new A.cB()
s.dD(a,b)
return s},
mj(a,b){var s=new A.cB()
s.dE(a,b)
return s},
kf(a,b,c){return 0},
mZ(){var s,r
for(s=$.bM;s!=null;s=$.bM){$.cH=null
r=s.b
$.bM=r
if(r==null)$.cG=null
s.a.$0()}},
n5(){$.jl=!0
try{A.mZ()}finally{$.cH=null
$.jl=!1
if($.bM!=null)$.jz().$1(A.kE())}},
n2(a){var s,r,q,p,o,n=$.bM
if(n==null){s=new A.dy(a)
r=$.cG
if(r==null){$.bM=$.cG=s
if(!$.jl)$.jz().$1(A.kE())}else $.cG=r.b=s
$.cH=$.cG
return}q=new A.dy(a)
p=$.cH
if(p==null){q.b=n
$.bM=$.cH=q}else{o=p.b
q.b=o
$.cH=p.b=q
if(o==null)$.cG=q}},
m_(a,b){var s=$.bi
if(s===B.W)return s.cc(s,a,t.F.a(b))
return s.cc(s,a,t.F.a(s.er(b,t.aF)))},
n1(a,b){A.n2(new A.im(a,b))},
i_:function i_(a){this.a=a},
hZ:function hZ(a,b,c){this.a=a
this.b=b
this.c=c},
i0:function i0(a){this.a=a},
i1:function i1(a){this.a=a},
cB:function cB(){this.c=0},
ib:function ib(a,b){this.a=a
this.b=b},
ia:function ia(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ap:function ap(a,b){var _=this
_.a=a
_.e=_.d=_.c=_.b=null
_.$ti=b},
bl:function bl(a,b){this.a=a
this.$ti=b},
dy:function dy(a){this.a=a
this.b=null},
hW:function hW(){},
hY:function hY(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hX:function hX(a,b,c){this.a=a
this.b=b
this.c=c},
im:function im(a,b){this.a=a
this.b=b},
q(a,b,c){return b.i("@<0>").L(c).i("ja<1,2>").a(A.kH(a,new A.aG(b.i("@<0>").L(c).i("aG<1,2>"))))},
z(a,b){return new A.aG(a.i("@<0>").L(b).i("aG<1,2>"))},
fo(a){return new A.av(a.i("av<0>"))},
C(a){return new A.av(a.i("av<0>"))},
a5(a,b){return b.i("jT<0>").a(A.nk(a,new A.av(b.i("av<0>"))))},
jg(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
kb(a,b,c){var s=new A.bj(a,b,c.i("bj<0>"))
s.c=a.e
return s},
d0(a,b){var s=a.gv(a)
if(s.n())return s.gq()
return null},
at(a,b){var s,r,q=A.fo(b)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.f)(a),++r)q.j(0,b.a(a[r]))
return q},
fp(a,b){var s=A.fo(b)
s.D(0,a)
return s},
jb(a){var s,r
if(A.jt(a))return"{...}"
s=new A.bD("")
try{r={}
B.a.j($.ag,a)
s.a+="{"
r.a=!0
a.U(0,new A.fq(r,s))
s.a+="}"}finally{if(0>=$.ag.length)return A.a($.ag,-1)
$.ag.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
av:function av(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
dG:function dG(a){this.a=a
this.c=this.b=null},
bj:function bj(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
A:function A(){},
N:function N(){},
fq:function fq(a,b){this.a=a
this.b=b},
aI:function aI(){},
cz:function cz(){},
n_(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.j_(r)
q=A.bZ(String(s),null)
throw A.i(q)}q=A.il(p)
return q},
il(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.dE(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.il(a[s])
return a},
jR(a,b,c){return new A.c3(a,b)},
mz(a){return a.W()},
m8(a,b){return new A.i4(a,[],A.ng())},
m9(a,b,c){var s,r=new A.bD(""),q=A.m8(r,b)
q.bn(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
dE:function dE(a,b){this.a=a
this.b=b
this.c=null},
dF:function dF(a){this.a=a},
cU:function cU(){},
cW:function cW(){},
c3:function c3(a,b){this.a=a
this.b=b},
d6:function d6(a,b){this.a=a
this.b=b},
fk:function fk(){},
fm:function fm(a){this.b=a},
fl:function fl(a){this.a=a},
i5:function i5(){},
i6:function i6(a,b){this.a=a
this.b=b},
i4:function i4(a,b,c){this.c=a
this.a=b
this.b=c},
cK(a,b,c){var s
A.u(a)
A.a9(c)
t.ck.a(b)
s=A.lT(a,c)
if(s!=null)return s
if(b!=null)return b.$1(a)
throw A.i(A.bZ(a,null))},
li(a,b){a=A.L(a,new Error())
if(a==null)a=A.ih(a)
a.stack=b.p(0)
throw a},
am(a,b,c,d){var s,r=c?J.jO(a,d):J.jN(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
lK(a,b,c){var s,r,q=A.b([],c.i("r<0>"))
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.f)(a),++r)B.a.j(q,c.a(a[r]))
q.$flags=1
return q},
o(a,b){var s,r
if(Array.isArray(a))return A.b(a.slice(0),b.i("r<0>"))
s=A.b([],b.i("r<0>"))
for(r=J.ah(a);r.n();)B.a.j(s,r.gq())
return s},
k2(a,b,c){return new A.d4(a,A.jQ(a,!1,b,c,!1,""))},
k7(a,b,c){var s=J.ah(b)
if(!s.n())return a
if(c.length===0){do a+=A.w(s.gq())
while(s.n())}else{a+=A.w(s.gq())
while(s.n())a=a+c+A.w(s.gq())}return a},
aP(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.i(A.l6(b,"name","No enum value with that name"))},
cX(a){if(typeof a=="number"||A.jk(a)||a==null)return J.b0(a)
if(typeof a=="string")return JSON.stringify(a)
return A.k_(a)},
lj(a,b){A.aY(a,"error",t.K)
A.aY(b,"stackTrace",t.l)
A.li(a,b)},
cO(a){return new A.cN(a)},
bT(a){return new A.az(!1,null,null,a)},
l6(a,b,c){return new A.az(!0,a,b,c)},
k0(a){var s=null
return new A.bB(s,s,!1,s,s,a)},
k1(a,b){return new A.bB(null,null,!0,a,b,"Value not in range")},
aS(a,b,c,d,e){return new A.bB(b,c,!0,a,d,"Invalid value")},
lU(a,b,c,d){if(a<b||a>c)throw A.i(A.aS(a,b,c,d,null))
return a},
je(a,b,c){if(0>a||a>c)throw A.i(A.aS(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.i(A.aS(b,a,c,"end",null))
return b}return c},
dm(a,b){if(a<0)throw A.i(A.aS(a,0,null,b,null))
return a},
fh(a,b,c,d){return new A.cY(b,!0,a,d,"Index out of range")},
bG(a){return new A.cr(a)},
k9(a){return new A.dv(a)},
lY(a){return new A.bC(a)},
I(a){return new A.cV(a)},
bZ(a,b){return new A.er(a,b)},
lD(a,b,c){var s,r
if(A.jt(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.b([],t.s)
B.a.j($.ag,a)
try{A.mW(a,s)}finally{if(0>=$.ag.length)return A.a($.ag,-1)
$.ag.pop()}r=A.k7(b,t.hf.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
j6(a,b,c){var s,r
if(A.jt(a))return b+"..."+c
s=new A.bD(b)
B.a.j($.ag,a)
try{r=s
r.a=A.k7(r.a,a,", ")}finally{if(0>=$.ag.length)return A.a($.ag,-1)
$.ag.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
mW(a,b){var s,r,q,p,o,n,m,l=a.gv(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.n())return
s=A.w(l.gq())
B.a.j(b,s)
k+=s.length+2;++j}if(!l.n()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gq();++j
if(!l.n()){if(j<=4){B.a.j(b,A.w(p))
return}r=A.w(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gq();++j
for(;l.n();p=o,o=n){n=l.gq();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.a.j(b,"...")
return}}q=A.w(p)
r=A.w(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.a.j(b,m)
B.a.j(b,q)
B.a.j(b,r)},
jU(a,b,c,d,e){return new A.b3(a,b.i("@<0>").L(c).L(d).L(e).i("b3<1,2,3,4>"))},
h5(a,b,c,d,e,f){var s
if(B.i===c){s=J.H(a)
b=J.H(b)
return A.ds(A.T(A.T($.cM(),s),b))}if(B.i===d){s=J.H(a)
b=J.H(b)
c=J.H(c)
return A.ds(A.T(A.T(A.T($.cM(),s),b),c))}if(B.i===e){s=J.H(a)
b=J.H(b)
c=J.H(c)
d=J.H(d)
return A.ds(A.T(A.T(A.T(A.T($.cM(),s),b),c),d))}if(B.i===f){s=J.H(a)
b=J.H(b)
c=J.H(c)
d=J.H(d)
e=J.H(e)
return A.ds(A.T(A.T(A.T(A.T(A.T($.cM(),s),b),c),d),e))}s=J.H(a)
b=J.H(b)
c=J.H(c)
d=J.H(d)
e=J.H(e)
f=J.H(f)
f=A.ds(A.T(A.T(A.T(A.T(A.T(A.T($.cM(),s),b),c),d),e),f))
return f},
b4:function b4(a){this.a=a},
dz:function dz(){},
E:function E(){},
cN:function cN(a){this.a=a},
cq:function cq(){},
az:function az(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bB:function bB(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
cY:function cY(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
cr:function cr(a){this.a=a},
dv:function dv(a){this.a=a},
bC:function bC(a){this.a=a},
cV:function cV(a){this.a=a},
dh:function dh(){},
ck:function ck(){},
i2:function i2(a){this.a=a},
er:function er(a,b){this.a=a
this.b=b},
e:function e(){},
aR:function aR(a,b,c){this.a=a
this.b=b
this.$ti=c},
an:function an(){},
D:function D(){},
bD:function bD(a){this.a=a},
kL(a,b,c){A.nd(c,t.H,"T","max")
return Math.max(c.a(a),c.a(b))},
dC:function dC(){},
dD:function dD(a){this.a=a},
l8(a){var s,r,q,p=t.S,o=A.C(p)
for(s=a.d,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)o.j(0,s[q].a)
for(s=a.f,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)o.j(0,s[q].a)
for(s=a.r,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)o.D(0,B.a.da(s[q],new A.eb(),p))
p=A.iw(a.b)
s=A.j(p)
r=s.i("n<1>")
p=A.o(new A.n(p,s.i("k(1)").a(new A.ec(o)),r),r.i("e.E"))
return p},
l7(a,b){var s,r,q,p,o,n,m,l,k,j=a.b,i=j.length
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
i=A.j(j)
k=new A.n(j,i.i("k(1)").a(new A.dZ()),i.i("n<1>")).gl(0)
i=s.c.length
j=n===0?0:o/n*0.5+Math.min(p,6)*0.5
return-1.6*i+j+k*0.35},
mC(a,b){var s,r,q,p,o
switch(a.b.a.c.a){case 4:s=b.A(500)
r=a.a
q=!1
if(r>=0){p=a.p3
o=p.length
if(o!==0){if(!(r<o))return A.a(p,r)
r=p[r].length!==0}else r=q}else r=q
r=r?800:0
r=400+s+r
s=r
break
case 5:s=a.RG===0?600+b.A(500):500+b.A(600)
break
case 3:s=1400+b.A(1600)
break
case 9:s=700+b.A(900)
break
case 8:s=900+b.A(900)
break
default:s=850+b.A(1000)+Math.min(a.gal().length,8)*50
break}return s},
lm(a,b){var s,r
if(b.a<0)return null
if(b.gdc())return b.b.a.c===B.q?A.lO(a,b):A.ln(a,b)
if(!b.gav())return null
s=b.b.a.c
A:{if(B.l===s||B.o===s){r=A.lq(a,b)
break A}if(B.r===s){r=A.lr(a,b)
break A}if(B.w===s){r=A.lp(a,b)
break A}if(B.p===s){r=A.q(["a","flip"],t.N,t.z)
break A}if(B.t===s){r=A.lo(a,b)
break A}if(B.u===s){r=A.lN(a,b)
break A}if(B.q===s){r=A.lP(a,b)
break A}if(B.v===s){r=A.lS(a,b)
break A}if(B.x===s){r=A.lR(a,b)
break A}if(B.f===s){r=A.z(t.N,t.z)
break A}r=null}if(s!==B.p)r.k(0,"tn",b.cy)
return r},
jL(a){return(a.b.aD()-0.5)*a.gaV()*1.6},
eG(a,b){var s=b.b
s=s==null?null:s.a
if(s==null){s=b.f
s=s==null?null:s.a}return s==null?-1:s},
lq(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a4.d,d=a4.b,c=d.p2.t(0,B.N),b=a4.a,a=a4.y,a0=a4.c,a1=a0.length,a2=b
do{a2=B.d.B(a2+a+a1,a1)
s=a0[a2]}while(!(s.d===0&&s.e===0)&&a2!==b)
r=s.c<=2
q=new A.eF(e)
for(a=a4.gal(),a0=a.length,a1=a4.k3>0,s=a3.b,p=a3.a!==B.A,o=null,n=-1/0,m=0;m<a.length;a.length===a0||(0,A.f)(a),++m){l=a[m]
k=B.a.gI(l)
j=A.cJ(k)
i=q.$1(l)
h=(s.aD()-0.5)*a3.gaV()*1.6+(l.length-1)*6
if(i.length===0)h+=k.e!=null&&k.b==null&&c?-1e4:1e4
else if(c&&J.j2(i,new A.eD())&&p)h-=600
if(j.e)h+=k.e!=null&&k.b==null&&c&&e.length<=4?14:-12
else{g=A.j(i)
h+=new A.n(i,g.i("k(1)").a(new A.eE(a3,k)),g.i("n<1>")).gl(0)*1.5}g=j.a
if(g>0){f=r?16:4
h+=f+g*0.4}if(j.b||j.c)h+=r?12:3
if(j.d)h+=5
if(a1)h+=30
if(k.f==null&&k.e==null)h+=k.c*0.3
if(h>n){n=h
o=l}}if(o==null||n<-400)return A.q(["a",a4.at?"pass":"draw"],t.N,t.z)
i=q.$1(o)
a=A.z(t.N,t.z)
a.k(0,"a","play")
a.k(0,"c",A.P(o))
if(A.cJ(B.a.gm(o)).e)a.k(0,"s",new A.eC(a3).$1(i))
if(d.dx&&i.length===1&&a3.X(55,85,96,100))a.k(0,"call",!0)
return a},
ln(a,b){var s,r,q=B.a.bd(b.CW,new A.es(b))
if(2>=q.length)return A.a(q,2)
s=q[2]
r=A.o(b.d,t.U)
B.a.R(r,new A.et(new A.eu(new A.ev(b))))
return A.q(["a","give","c",A.P(A.bE(r,0,A.aY(s,"count",t.S),A.j(r).c))],t.N,t.z)},
lr(a8,a9){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5=a9.gbi(),a6=a9.b.p2.t(0,B.P),a7=new A.eJ(a9)
for(s=a9.gN(),r=s.$ti,s=new A.ap(s.a(),r.i("ap<1>")),q=a9.a,r=r.c,p=a9.c,o=!1;s.n();){n=s.b
if(n==null)n=r.a(n)
if(n!==q){if(n>>>0!==n||n>=p.length)return A.a(p,n)
n=p[n].c<=2}else n=!1
if(n)o=!0}for(s=a9.gal(),r=s.length,q=a5.b,p=J.a8(q),n=a9.d,m=a8.b,l=a8.a!==B.A,k=A.j(n),j=k.i("k(1)"),k=k.i("n<1>"),i=!o,h=null,g=-1/0,f=0;f<s.length;s.length===r||(0,A.f)(s),++f){e=s[f]
d=B.a.gm(e).c
c=a5.a8(d)
b=n.length-e.length
a=(m.aD()-0.5)*a8.gaV()*1.6
if(b===0)a+=d===2&&a6?-1e4:1e4
if(b>0&&a6&&l&&new A.n(n,j.a(new A.eH(e)),k).a4(0,new A.eI()))a-=60
a0=p.gC(q)?2.2:1.5
a1=e.length
a2=a7.$1(d)
a3=e.length
if(typeof a2!=="number")return a2.bp()
a=a-c*a0+a1*7-(a2-a3)*6
if(c>=14)a-=n.length>5&&i?14:2
if(a3===4)a+=6
if(a>g){g=a
h=e}}if(h==null)return A.q(["a","pass"],t.N,t.z)
a4=!i||n.length<=4?-60:-30
if(a9.gd1()&&g<a4)return A.q(["a","pass"],t.N,t.z)
return A.q(["a","play","c",A.P(h)],t.N,t.z)},
lp(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=t.S,c=A.z(d,t.v)
for(s=b.d,r=s.length,q=t.Y,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){o=s[p]
n=o.c
m=c.h(0,n)
if(m==null){m=A.b([],q)
c.k(0,n,m)
n=m}else n=m
B.a.j(n,o)}r=b.ok
if(r===0){d=c.$ti.i("ab<1>")
l=A.o(new A.ab(c,d),d.i("e.E"))
B.a.R(l,new A.ey(c))
d=a.X(45,25,10,5)?a.b.A(l.length):0
if(!(d>=0&&d<l.length))return A.a(l,d)
k=l[d]
d=c.h(0,k)
d.toString
j=A.o(d,t.U)
d=j.length
if(d<3&&s.length>d+1&&a.X(25,30,30,25))B.a.j(j,B.a.bd(s,new A.ez(j)))
return A.q(["a","play","c",A.P(j),"r",k],t.N,t.z)}i=c.h(0,r)
if(i==null)i=B.b
r=b.p2
h=B.a.gI(r)
g=B.a.a_(r,0,new A.eA(),d)
q=Math.max(0,g-4)
n=i.length
f=4+h*9+q*14+n*16-Math.min(30,g*2)
if(n===0)f+=12
q=b.c
m=b.z
if(!(m>=0&&m<q.length))return A.a(q,m)
if(q[m].c===0)f+=45
if(a.a===B.A)f=f*0.6+10
if(h+n>4)f=100
if(a.b.A(100)<f)return A.q(["a","doubt","v",r.length],t.N,t.z)
if(i.length!==0)return A.q(["a","play","c",A.P(i)],t.N,t.z)
e=A.o(s,t.U)
B.a.R(e,new A.eB(c))
return A.q(["a","play","c",A.P(A.bE(e,0,A.aY(s.length>6&&a.X(15,25,30,25)?2:1,"count",d),A.j(e).c))],t.N,t.z)},
lo(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=b0.RG
if(a8===0)return A.q(["a","roll"],t.N,t.z)
s=b0.b.p2.t(0,B.y)
r=b0.c.length
q=new A.ex(r,b0)
for(p=b0.R8,o=b0.a,n=A.jr(p,o,a8,s),m=n.length,l=r===2,k=a9.b,j=o*2,i=-1,h=-1/0,g=0;g<n.length;n.length===m||(0,A.f)(n),++g){f=n[g]
if(!(o>=0&&o<p.length))return A.a(p,o)
e=p[o]
if(!(f<e.length))return A.a(e,f)
d=e[f]
c=A.dN(p,o,f,a8,s)
if(c<1||c>56)b=-1
else{if(l)e=j
else e=o
b=B.d.B(e*14+c-1,56)}a=(k.aD()-0.5)*a9.gaV()*1.6+c*0.12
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
else a7=B.d.B((l?a4:a1)*14+a6-1,56)
if(a7===b)a+=18+a6*0.5}}++a1}if(d<1||d>56)e=-1
else e=B.d.B((l?j:o)*14+d-1,56)
e=q.$1(e)
if(typeof e!=="number")return e.b1()
a0=q.$1(b)
if(typeof a0!=="number")return a0.b1()
a+=e*5-a0*6
if(a>h){h=a
i=f}}return A.q(["a","move","h",i],t.N,t.z)},
ce(a,b,c){return B.a.a6(b,new A.fZ(c))},
fX(a,b,c){return B.a.a6(b,new A.fY(c))},
lN(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=b.to.h(0,"bid")
if(g==null)g=0
if(g>0)return A.lM(a,b,g)
s=b.gdh()
r=b.gal()
q=A.j(r)
p=q.i("y<1,l>")
o=A.o(new A.y(r,q.i("l(1)").a(new A.fy()),p),p.i("K.E"))
n=b.gbk()
if(o.length===1||a.X(35,10,2,0)){r=a.b.A(o.length)
if(!(r>=0&&r<o.length))return A.a(o,r)
return A.q(["a","play","c",A.b([o[r].gF()],t.s)],t.N,t.z)}m=new A.fE(s)
r=n.length
if(r===0){r=A.j(o)
q=r.i("k(1)")
r=r.i("n<1>")
p=r.i("e.E")
l=A.o(new A.n(o,q.a(new A.fz(s)),r),p)
if(l.length!==0)return A.q(["a","play","c",A.b([B.a.gm(l).gF()],t.s)],t.N,t.z)
k=A.o(new A.n(o,q.a(new A.fA(s)),r),p)
return A.q(["a","play","c",A.b([A.ce(a,k.length===0?o:k,m).gF()],t.s)],t.N,t.z)}if(r>=2&&A.iY(n,s,A.jx())===n.length-2){r=A.j(o)
q=r.i("n<1>")
k=A.o(new A.n(o,r.i("k(1)").a(new A.fB(s)),q),q.i("e.E"))
r=k.length===0?o:k
return A.q(["a","play","c",A.b([A.fX(a,r,new A.fC(s)).gF()],t.s)],t.N,t.z)}r=A.b([],t.Y)
for(q=o.length,p=t.U,j=0;j<o.length;o.length===q||(0,A.f)(o),++j){i=o[j]
h=A.o(n,p)
h.push(i)
if(A.iY(h,s,A.jx())===n.length)r.push(i)}if(r.length!==0)return A.q(["a","play","c",A.b([A.ce(a,r,new A.fD(s)).gF()],t.s)],t.N,t.z)
return A.q(["a","play","c",A.b([A.ce(a,o,m).gF()],t.s)],t.N,t.z)},
lM(a,b,c){var s,r,q,p,o,n,m,l,k=b.r,j=k.length===0?null:B.a.gm(B.a.gm(k)),i=new A.fx(b,j,a)
k=a.a.a
if(!(k<4))return A.a(B.ao,k)
s=B.ao[k]
if(j==null)return A.q(["a","bid"],t.N,t.z)
if(c===1){k=j.f.a
r=i.$1(k)
if(typeof r!=="number")return r.f4()
q=t.N
p=t.z
return r>=s?A.q(["a","bid","s",k],q,p):A.q(["a","bid"],q,p)}for(k=j.f,o=-1,n=0,m=0;m<4;++m){if(m===k.a)continue
l=i.$1(m)
if(l>n){n=l
o=m}}k=t.N
r=t.z
return n>=s?A.q(["a","bid","s",o],k,r):A.q(["a","bid"],k,r)},
jc(a,b){var s,r=b.f
if(r===B.G&&b.c>=12)r=40+b.c
else{s=b.c
r=r===B.F?20+s:s}return r},
jX(a){return new A.h3(a)},
lO(a,b){var s=A.o(b.d,t.U)
B.a.R(s,new A.fF(a))
if(a.X(40,10,0,0))B.a.a7(s,a.b)
return A.q(["a","give","c",A.P(A.bE(s,0,A.aY(3,"count",t.S),A.j(s).c))],t.N,t.z)},
lP(a,b){var s,r,q,p,o,n,m,l,k=b.gal(),j=A.j(k),i=j.i("y<1,l>"),h=A.o(new A.y(k,j.i("l(1)").a(new A.fG()),i),i.i("K.E")),g=b.gbk()
if(h.length===1||a.X(35,10,2,0)){k=a.b.A(h.length)
if(!(k>=0&&k<h.length))return A.a(h,k)
return A.q(["a","play","c",A.b([h[k].gF()],t.s)],t.N,t.z)}if(g.length===0){k=A.j(h)
j=k.i("n<1>")
s=A.o(new A.n(h,k.i("k(1)").a(new A.fH()),j),j.i("e.E"))
k=s.length===0?h:s
return A.q(["a","play","c",A.b([A.ce(a,k,A.jX(a)).gF()],t.s)],t.N,t.z)}r=B.a.gm(g).f
if(B.a.gm(h).f!=r)return A.q(["a","play","c",A.b([A.fX(a,h,A.jX(a)).gF()],t.s)],t.N,t.z)
k=A.j(g)
j=A.j(h)
i=j.i("k(1)")
j=j.i("n<1>")
q=j.i("e.E")
p=A.o(new A.n(h,i.a(new A.fI(new A.bd(new A.n(g,k.i("k(1)").a(new A.fJ(r)),k.i("n<1>")),k.i("c(1)").a(new A.fK()),k.i("bd<1,c>")).a6(0,B.ae))),j),q)
if(p.length!==0)return A.q(["a","play","c",A.b([A.fX(a,p,new A.fL()).gF()],t.s)],t.N,t.z)
k=g.length
o=b.c.length
n=B.a.a4(g,new A.fM())
m=A.o(new A.n(h,i.a(new A.fN()),j),q)
l=m.length===0?h:m
return A.q(["a","play","c",A.b([(k===o-1&&n?A.fX(a,l,new A.fO()):A.ce(a,l,new A.fP())).gF()],t.s)],t.N,t.z)},
lS(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=b.to,f=g.h(0,"o"+b.a)===1,e=b.d
if(!b.at){g=b.f
s=g.length===0?null:B.a.gI(g)
if(s!=null)g=!(s.f!=null&&s.c===0)&&a.X(10,50,85,95)
else g=!1
if(g){g=A.o(e,t.U)
g.push(s)
g=A.jV(a,g)
r=A.j(g)
if(!new A.n(g,r.i("k(1)").a(new A.h_(s)),r.i("n<1>")).gC(0))return A.q(["a","take"],t.N,t.z)}return A.q(["a","draw"],t.N,t.z)}q=A.jV(a,e)
p=B.a.a_(q,0,new A.h0(),t.S)
if(q.length!==0)r=(f||p>=51)&&a.X(60,90,100,100)
else r=!1
if(r){g=A.b([],t.E)
for(r=q.length,o=0;o<q.length;q.length===r||(0,A.f)(q),++o)g.push(A.P(q[o]))
return A.q(["a","meld","m",g],t.N,t.z)}if(f&&e.length>1)for(r=b.r,n=t.U,m=0;m<r.length;++m)for(l=e.length,o=0;o<e.length;e.length===l||(0,A.f)(e),++o){k=e[o]
if(!(m<r.length))return A.a(r,m)
j=A.o(r[m],n)
j.push(k)
if(A.bP(j)!=null)return A.q(["a","add","k",m,"c",A.b([k.gF()],t.s)],t.N,t.z)}r=A.j(e)
n=r.i("n<1>")
i=A.o(new A.n(e,r.i("k(1)").a(new A.h1(g.h(0,"tk"))),n),n.i("e.E"))
h=i.length===0?e:i
return A.q(["a","play","c",A.b([A.ce(a,h,new A.h2(e,a)).gF()],t.s)],t.N,t.z)},
jV(a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=A.j(a7),a5=a4.i("k(1)")
a4=a4.i("n<1>")
s=a4.i("e.E")
r=A.o(new A.n(a7,a5.a(A.nE()),a4),s)
q=A.o(new A.n(a7,a5.a(new A.fQ()),a4),s)
a4=t.u
p=A.b([],a4)
for(a5=t.e_,s=t.U,o=2;o<=14;++o){n=A.z(a5,s)
for(m=q.length,l=0;l<q.length;q.length===m||(0,A.f)(q),++l){k=q[l]
if(k.c===o){j=k.f
j.toString
n.de(j,new A.fR(k))}}m=n.$ti.i("ac<2>")
i=A.o(new A.ac(n,m),m.i("e.E"))
if(i.length>=3)B.a.j(p,i)
if(i.length===2&&r.length!==0){m=A.o(i,s)
m.push(B.a.gm(r))
B.a.j(p,m)}}for(a5=t.Y,m=t.S,l=0;l<4;++l){h=B.B[l]
g=A.z(m,s)
for(j=q.length,f=0;f<q.length;q.length===j||(0,A.f)(q),++f){k=q[f]
if(k.f===h)g.de(k.c,new A.fS(k))}j=g.$ti.i("ab<1>")
e=A.o(new A.ab(g,j),j.i("e.E"))
B.a.dn(e)
for(d=0;d<e.length;d=b){j=g.h(0,e[d])
j.toString
c=A.b([j],a5)
b=d+1
a=b
for(;;){j=e.length
if(!(a<j&&e[a]===e[a-1]+1))break
j=A.o(c,s)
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
B.a.j(p,A.b([j,a0,B.a.gm(r)],a5))}}}B.a.am(p,new A.fT())
B.a.R(p,new A.fU())
a1=A.C(m)
a2=A.b([],a4)
for(a4=p.length,l=0;l<p.length;p.length===a4||(0,A.f)(p),++l){a3=p[l]
if(B.a.E(a3,new A.fV(a1)))continue
B.a.j(a2,a3)
a1.D(0,B.a.da(a3,new A.fW(),m))}return a2},
lR(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=A.b([],t.p)
for(s=b.R8,r=s.length,q=t.S,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){o=A.o(s[p],q)
g.push(o)}n=b.a+1
s=A.b([],t.t)
for(p=0;p<7;++p){m=B.a4[p]
if(A.bS(g,m)>=0)s.push(m)}if(a.X(30,8,0,0)){g=a.b.A(s.length)
if(!(g>=0&&g<s.length))return A.a(s,g)
return A.q(["a","drop","k",s[g]],t.N,t.z)}r=a.a.a
if(!(r<4))return A.a(B.ap,r)
l=B.ap[r]
k=B.a.gm(s)
for(r=s.length,q=3-n,o=l-1,j=3221225472,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){m=s[p]
i=A.bS(g,m)
if(!(i>=0&&i<g.length))return A.a(g,i)
B.a.k(g[i],m,n)
h=A.jw(g,i,m).length!==0?1048576:-A.jW(a,g,q,o,-1073741824,1073741824)
if(!(i<g.length))return A.a(g,i)
B.a.k(g[i],m,0)
if(h>j){j=h
k=m}}return A.q(["a","drop","k",k],t.N,t.z)},
jW(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j,i=A.b([],t.t)
for(s=0;s<7;++s){r=B.a4[s]
if(A.bS(b,r)>=0)i.push(r)}q=i.length
if(q===0)return 0
if(d<=0)return A.lQ(a,b,c)
for(p=3-c,o=d-1,n=-f,m=1048576+d,l=3221225472,s=0;s<i.length;i.length===q||(0,A.f)(i),++s){r=i[s]
k=A.bS(b,r)
if(!(k>=0&&k<b.length))return A.a(b,k)
B.a.k(b[k],r,c)
j=A.jw(b,k,r).length!==0?m:-A.jW(a,b,p,o,n,-e)
if(!(k<b.length))return A.a(b,k)
B.a.k(b[k],r,0)
if(j>l)l=j
if(l>e)e=l
if(e>=f)break}return l},
lQ(a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
for(s=a1.length,r=3-a2,q=0,p=0;p<6;++p){if(!(p<s))return A.a(a1,p)
o=a1[p]
if(3>=o.length)return A.a(o,3)
o=o[3]
if(o===a2)q+=3
if(o===r)q-=3}for(n=0;n<4;++n){o=B.at[n]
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
if(a===r)++e}if(e===0){if(!(f<5))return A.a(B.ar,f)
q+=B.ar[f]}if(f===0){if(!(e<5))return A.a(B.av,e)
q-=B.av[e]}}}return q},
dI:function dI(a,b,c,d,e,f,g,h,i,j){var _=this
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
i8:function i8(a){this.a=a},
i9:function i9(a){this.a=a},
ae:function ae(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=!1},
cQ:function cQ(a,b){this.a=a
this.b=b},
ed:function ed(a){this.a=a},
eb:function eb(){},
ec:function ec(a){this.a=a},
e0:function e0(a){this.a=a},
e_:function e_(a){this.a=a},
e4:function e4(){},
e5:function e5(){},
e6:function e6(){},
e2:function e2(){},
e7:function e7(a){this.a=a},
e8:function e8(a){this.a=a},
e9:function e9(a){this.a=a},
ea:function ea(){},
e1:function e1(a,b,c){this.a=a
this.b=b
this.c=c},
dZ:function dZ(){},
e3:function e3(){},
eF:function eF(a){this.a=a},
eC:function eC(a){this.a=a},
eD:function eD(){},
eE:function eE(a,b){this.a=a
this.b=b},
es:function es(a){this.a=a},
ev:function ev(a){this.a=a},
ew:function ew(a){this.a=a},
eu:function eu(a){this.a=a},
et:function et(a){this.a=a},
eJ:function eJ(a){this.a=a},
eK:function eK(a){this.a=a},
eH:function eH(a){this.a=a},
eI:function eI(){},
ey:function ey(a){this.a=a},
ez:function ez(a){this.a=a},
eA:function eA(){},
eB:function eB(a){this.a=a},
ex:function ex(a,b){this.a=a
this.b=b},
fZ:function fZ(a){this.a=a},
fY:function fY(a){this.a=a},
fy:function fy(){},
fE:function fE(a){this.a=a},
fz:function fz(a){this.a=a},
fA:function fA(a){this.a=a},
fB:function fB(a){this.a=a},
fC:function fC(a){this.a=a},
fD:function fD(a){this.a=a},
fx:function fx(a,b,c){this.a=a
this.b=b
this.c=c},
h3:function h3(a){this.a=a},
fF:function fF(a){this.a=a},
fG:function fG(){},
fH:function fH(){},
fJ:function fJ(a){this.a=a},
fK:function fK(){},
fI:function fI(a){this.a=a},
fL:function fL(){},
fM:function fM(){},
fN:function fN(){},
fO:function fO(){},
fP:function fP(){},
h_:function h_(a){this.a=a},
h0:function h0(){},
h1:function h1(a){this.a=a},
h2:function h2(a,b){this.a=a
this.b=b},
fQ:function fQ(){},
fR:function fR(a){this.a=a},
fS:function fS(a){this.a=a},
fT:function fT(){},
fU:function fU(){},
fV:function fV(a){this.a=a},
fW:function fW(){},
eM(a){var s=$.jM.h(0,a)
if(s==null){s=A.ls(a)
$.jM.k(0,a,s)}return s},
ls(a){var s,r,q,p,o,n,m,l,k,j="Carte invalide",i=null,h=B.e.O(a,".")
if(h<1)throw A.i(A.bZ(j,a))
s=A.cK(B.e.aS(a,h+1),i,i)
r=B.e.a2(a,0,h)
for(q=0;q<8;++q){p=B.K[q]
if(p.c===r)return new A.l(s,i,0,p,i,i)}for(o=r.length,q=0;q<4;++q){p=B.B[q]
if(0>=o)return A.a(r,0)
if(p.c===r[0])return new A.l(s,i,A.cK(B.e.aS(r,1),i,i),i,i,p)}n=A.d0(new A.n(B.a2,t.a2.a(new A.eL(r)),t.gU),t._)
m=n==null
if(m){if(0>=o)return A.a(r,0)
l=r[0]!=="n"}else l=!1
if(l)throw A.i(A.bZ("Couleur invalide",a))
for(l=o>1,q=0;q<4;++q){k=B.bv[q]
if(l&&k.c===r[1])return new A.l(s,n,o>2?A.cK(B.e.aS(r,2),i,i):0,i,k,i)}if(m)throw A.i(A.bZ(j,a))
return new A.l(s,n,A.cK(B.e.aS(r,1),i,i),i,i,i)},
b6(a){var s,r,q,p=A.b([],t.Y)
t.g.a(a)
s=a==null?B.n:a
r=s.length
q=0
for(;q<s.length;s.length===r||(0,A.f)(s),++q)p.push(A.eM(A.u(s[q])))
return p},
P(a){var s,r=A.b([],t.s)
for(s=J.ah(a);s.n();)r.push(s.gq().gF())
return r},
iw(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=null,b=A.b([],t.Y)
A:{s=a.a.c
if(B.f===s)break A
if(B.l===s){for(r=0,q=0;q<4;++q){p=B.a2[q]
for(o=0;o<=9;++o){n=r+1
B.a.j(b,new A.l(r,p,o,c,c,c))
if(o>0){r=n+1
B.a.j(b,new A.l(n,p,o,c,c,c))}else r=n}for(m=0;m<2;++m,r=n){n=r+1
B.a.j(b,new A.l(r,p,0,c,B.a9,c))
r=n+1
B.a.j(b,new A.l(n,p,0,c,B.a8,c))
n=r+1
B.a.j(b,new A.l(r,p,2,c,B.V,c))}}for(m=0;m<4;++m,r=n){n=r+1
B.a.j(b,new A.l(r,c,0,c,B.a7,c))}for(q=0;q<9;++q,r=n){n=r+1
B.a.j(b,new A.l(r,c,B.by[q],c,B.V,c))}return b}if(B.t===s||B.x===s)return b
if(B.u===s){for(r=0,q=0;q<4;++q){l=B.B[q]
for(o=7;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.l(r,c,o,c,c,l))}}return b}if(B.q===s){for(k=a.b===3,r=0,q=0;q<4;++q){l=B.B[q]
for(j=l===B.ay,o=2;o<=14;++o){if(k&&j&&o===2)continue
n=r+1
B.a.j(b,new A.l(r,c,o,c,c,l))
r=n}}return b}if(B.v===s){for(r=0,i=0;i<2;++i)for(q=0;q<4;++q){l=B.B[q]
for(o=2;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.l(r,c,o,c,c,l))}}for(q=0;q<4;++q,r=n){n=r+1
B.a.j(b,new A.l(r,c,0,c,c,B.B[q]))}return b}if(B.r===s||B.o===s||B.w===s||B.p===s){k=s===B.o
j=a.b>4
r=0
i=0
for(;;){if(!(i<(k&&j?2:1)))break
for(q=0;q<4;++q){l=B.B[q]
for(o=2;o<=14;++o,r=n){n=r+1
B.a.j(b,new A.l(r,c,o,c,c,l))}}++i}return b}}for(k=a.r,j=a.w,h=a.x,r=0,g=0;g<k;++g)for(f=j.length,q=0;q<j.length;j.length===f||(0,A.f)(j),++q){p=j[q]
for(e=h.length,d=0;d<h.length;h.length===e||(0,A.f)(h),++d,r=n){n=r+1
B.a.j(b,new A.l(r,p,h[d],c,c,c))}}for(k=a.y,q=0;q<8;++q){l=B.K[q]
m=0
for(;;){j=k.h(0,l)
if(!(m<(j==null?0:j)))break
n=r+1
B.a.j(b,new A.l(r,c,0,l,c,c));++m
r=n}}return b},
a6:function a6(a,b,c){this.c=a
this.a=b
this.b=c},
Y:function Y(a,b,c){this.c=a
this.a=b
this.b=c},
aV:function aV(a,b,c){this.c=a
this.a=b
this.b=c},
ad:function ad(a,b,c){this.c=a
this.a=b
this.b=c},
l:function l(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
eL:function eL(a){this.a=a},
k5(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){return new A.hA(a1,a7,i,b4,a5,a6,d,b1,b5,a3,p,r,q,s,a4,a2,f,e,a9,b,b0,n,m,o,j,k,b2,b3,h,g,a0,a,c,a8,l)},
dp(c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2=t.s,c3=t.bB,c4=t.bx,c5=A.o(new A.y(A.b(A.u(c6.h(0,"flags")).split(""),c2),c3.a(new A.hB()),c4),c4.i("K.E"))
c4=A.b(A.u(c6.h(0,"powers")).split(","),c2)
t.e4.a(A.jp())
s=t.bt
r=s.i("K.E")
q=A.o(new A.y(c4,A.jp(),s),r)
p=A.dK(c6.h(0,"events"))
if(p==null)p=""
c4=A.aP(B.bx,A.u(c6.h(0,"mode")),t.dI)
o=A.d(c6.h(0,"seats"))
n=A.d(c6.h(0,"hand"))
m=A.d(c6.h(0,"turn"))
l=A.d(c6.h(0,"react"))
k=A.d(c6.h(0,"rounds"))
j=A.d(c6.h(0,"copies"))
i=A.b([],t.r)
for(h=A.u(c6.h(0,"suits")).split(""),g=h.length,f=0;f<g;++f)i.push(B.a.bd(B.a2,new A.hC(h[f])))
s=A.o(new A.y(A.b(A.u(c6.h(0,"values")).split(","),c2),A.jp(),s),r)
r=A.z(t.a,t.S)
for(f=0;f<8;++f){e=B.K[f]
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
a9=A.aP(B.br,A.u(c6.h(0,"draw")),t.cZ)
b0=A.d(c6.h(0,"atk"))
b1=A.d(c6.h(0,"steal"))
b2=A.d(c6.h(0,"pen"))
b3=A.d(c6.h(0,"win"))
b4=t.h
b5=A.C(b4)
for(b6=A.b(p.split(","),c2),b7=c3.a(new A.hD()),b6=B.a.gv(b6),b8=t.fj,b7=new A.Z(b6,b7,b8);b7.n();)b5.j(0,A.aP(B.bp,b6.gq(),b4))
b4=A.d(c6.h(0,"evp"))
b6=A.d(c6.h(0,"max"))
b7=A.aP(B.bw,A.u(c6.h(0,"bot")),t.bj)
b9=t.V
c0=A.C(b9)
c1=A.dK(c6.h(0,"house"))
c2=A.b((c1==null?"":c1).split(","),c2)
c3=c3.a(new A.hE())
c2=B.a.gv(c2)
b8=new A.Z(c2,c3,b8)
while(b8.n())c0.j(0,A.aP(B.bq,c2.gq(),b9))
return A.k5(a7,b0,b7,j,a0,a9,b4,b5,n,a3,a4,c0,b2,a2,b3,g,c,d,a8,b6,c4,a,r,b,l,k,o,h,a1,b1,i,a5,a6,m,s)},
G:function G(a,b,c){this.c=a
this.a=b
this.b=c},
a4:function a4(a,b){this.a=a
this.b=b},
R:function R(a,b){this.a=a
this.b=b},
aO:function aO(a,b){this.a=a
this.b=b},
aA:function aA(a,b){this.a=a
this.b=b},
a_:function a_(a,b){this.a=a
this.b=b},
hA:function hA(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5){var _=this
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
hF:function hF(){},
hL:function hL(){},
hM:function hM(){},
hG:function hG(){},
hH:function hH(a){this.a=a},
hI:function hI(){},
hJ:function hJ(){},
hK:function hK(){},
hB:function hB(){},
hC:function hC(a){this.a=a},
hD:function hD(){},
hE:function hE(){},
j3(a,b){var s,r=a.a.a.c
A:{if(B.f===r){s=new A.X(a,b,A.b([],t.m))
break A}if(B.l===r||B.o===r){s=new A.d7(a,b,A.b([],t.m))
break A}if(B.r===r){s=new A.dj(a,b,A.b([],t.m))
break A}if(B.w===r){s=new A.d8(a,b,A.b([],t.m))
break A}if(B.p===r){s=new A.cP(a,b,A.b([],t.m))
break A}if(B.t===r){s=new A.cR(a,b,A.b([],t.m))
break A}if(B.u===r){s=new A.bU(a,b,A.b([],t.m))
break A}if(B.q===r){s=new A.bX(a,b,A.b([],t.m))
break A}if(B.v===r){s=new A.ch(a,b,A.b([],t.m))
break A}if(B.x===r){s=new A.dl(a,b,A.b([],t.m))
break A}s=null}return s},
lt(a,b,c,d){var s,r,q,p,o,n,m,l,k=a.d2(b.length).c1()
if(k.length!==0)throw A.i(A.bT("Configuration invalide : "+A.w(k)))
if(A.at(b,A.j(b).c).a!==b.length)throw A.i(A.bT("Joueurs en double"))
s=A.b([],t.c)
for(r=t.Y,q=t.N,p=t.S,o=a.id,n=0;n<b.length;++n){m=b[n]
l=o?B.d.B(n,2):n
s.push(new A.aH(m,l,A.b([],r),A.z(q,p)))}s=A.j3(A.j4(a,s),c)
s.c4(d)
return s},
lu(a,b,c,d,e,f,g){var s,r,q,p,o=t.S,n=A.z(o,o)
for(s=0;s<b;++s){r=g.$1(s)
q=n.h(0,g.$1(s))
if(q==null)q=0
p=f.$1(s)
if(typeof p!=="number")return A.bn(p)
n.k(0,r,q+p)}o=J.j7(b,o)
for(s=0;s<b;++s)o[s]=s
B.a.R(o,new A.f2(a,new A.f1(c),n,g,f,d,e))
return o},
lv(a){return A.lu(a.b,a.c.length,new A.f3(a),new A.f4(a),new A.f5(a),new A.f6(a),new A.f7(a))},
np(a,b,c){var s
if(c<1||c>56)s=-1
else s=B.d.B((b===2?a*2:a)*14+c-1,56)
return s},
dN(a,b,c,d,e){var s,r,q,p,o,n
if(!(b>=0&&b<a.length))return A.a(a,b)
s=a[b]
r=s.length
if(!(c>=0&&c<r))return A.a(s,c)
q=s[c]
if(q===62)return-1
if(q===0)p=d===6?1:-1
else p=q+d
if(p>62)p=e?-1:62
if(p<0)return-1
for(o=p!==62,n=0;n<r;++n)if(n!==c&&o&&s[n]===p)return-1
return p},
jr(a,b,c,d){var s=A.b([],t.t),r=0
for(;;){if(!(b>=0&&b<a.length))return A.a(a,b)
if(!(r<a[b].length))break
if(A.dN(a,b,r,c,d)>0)s.push(r);++r}return s},
X:function X(a,b,c){this.a=a
this.b=b
this.c=c},
eN:function eN(a){this.a=a},
eV:function eV(a){this.a=a},
eO:function eO(){},
eY:function eY(){},
eW:function eW(){},
eX:function eX(){},
eT:function eT(a){this.a=a},
eU:function eU(a){this.a=a},
eZ:function eZ(){},
f_:function f_(){},
f0:function f0(a){this.a=a},
eR:function eR(a){this.a=a},
eS:function eS(){},
eQ:function eQ(a,b,c){this.a=a
this.b=b
this.c=c},
eP:function eP(){},
f1:function f1(a){this.a=a},
f2:function f2(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
f6:function f6(a){this.a=a},
f4:function f4(a){this.a=a},
f5:function f5(a){this.a=a},
f3:function f3(a){this.a=a},
f7:function f7(a){this.a=a},
cP:function cP(a,b,c){this.a=a
this.b=b
this.c=c},
dQ:function dQ(a){this.a=a},
dR:function dR(a,b){this.a=a
this.b=b},
dS:function dS(a){this.a=a},
cR:function cR(a,b,c){this.a=a
this.b=b
this.c=c},
ef:function ef(){},
eg:function eg(){},
d7:function d7(a,b,c){this.a=a
this.b=b
this.c=c},
ft:function ft(){},
fr:function fr(a){this.a=a},
fs:function fs(a){this.a=a},
d8:function d8(a,b,c){this.a=a
this.b=b
this.c=c},
fv:function fv(){},
fu:function fu(a){this.a=a},
fw:function fw(a){this.a=a},
cp:function cp(){},
hS:function hS(){},
hT:function hT(a){this.a=a},
bU:function bU(a,b,c){this.a=a
this.b=b
this.c=c},
dX:function dX(a){this.a=a},
dY:function dY(a){this.a=a},
dW:function dW(a){this.a=a},
dT:function dT(){},
dU:function dU(a,b){this.a=a
this.b=b},
dV:function dV(a){this.a=a},
bX:function bX(a,b,c){this.a=a
this.b=b
this.c=c},
eq:function eq(){},
ep:function ep(){},
el:function el(a){this.a=a},
em:function em(){},
ej:function ej(){},
en:function en(){},
eo:function eo(){},
eh:function eh(){},
ei:function ei(a){this.a=a},
ek:function ek(a){this.a=a},
dj:function dj(a,b,c){this.a=a
this.b=b
this.c=c},
hb:function hb(){},
ha:function ha(){},
hc:function hc(a){this.a=a},
h8:function h8(a){this.a=a},
h7:function h7(a){this.a=a},
h9:function h9(a){this.a=a},
hd:function hd(a){this.a=a},
dl:function dl(a,b,c){this.a=a
this.b=b
this.c=c},
he:function he(){},
ch:function ch(a,b,c){this.a=a
this.b=b
this.c=c},
hg:function hg(a){this.a=a},
hh:function hh(){},
hi:function hi(a){this.a=a},
hk:function hk(a){this.a=a},
hj:function hj(){},
hf:function hf(a,b){this.a=a
this.b=b},
hl:function hl(a){this.a=a},
hm:function hm(){},
cn:function cn(){},
hR:function hR(){},
hO:function hO(a,b){this.a=a
this.b=b},
hQ:function hQ(a){this.a=a},
hP:function hP(a){this.a=a},
lx(a,b){var s=new A.fc()
s.dB(a,b)
return s},
fc:function fc(){this.a=$},
fd:function fd(){},
fg:function fg(a){this.a=a},
fe:function fe(a,b){this.a=a
this.b=b},
ff:function ff(a){this.a=a},
nD(a){var s,r,q=a.length
if(q<2)return A.am(q,0,!1,t.S)
s=A.b([],t.t)
for(r=0;r<q;++r)s.push(A.mA(a,r))
return s},
mA(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f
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
f=B.m.aR(q?g-10:g)
return p+f<0?-p:f},
dn:function dn(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
k3(a,b,c,d,e,f,g,h,i,j){var s=A.b([],t.d),r=t.N,q=A.b([],t.cA),p=A.b([],t.X),o=A.b([],t.gP),n=A.b([],t.ej),m=$.kR()
return new A.hn(e,b,c,j,a,m,f,g,d,i,s,B.a6,A.C(r),q,p,o,A.z(r,t.dy),A.z(r,t.L),A.z(r,t.S),n)},
lW(a,b,c,d){var s,r,q,p,o,n,m,l=t.f,k=A.k3(b,A.u(a.h(0,"code")),A.dp(l.a(a.h(0,"cfg"))),12e3,c,A.U(a.h(0,"pub")),A.U(a.h(0,"rk")),null,15e3,d),j=b.$0(),i=j-A.d(a.h(0,"now")),h=k.Q,g=A.b([],t.d)
for(s=t.j.a(a.h(0,"m")),r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q){p=l.a(s[q])
o=new A.aj(A.u(p.h(0,"id")),A.u(p.h(0,"n")),A.U(p.h(0,"bot")))
o.d=A.u(p.h(0,"av"))
o.e=A.u(p.h(0,"fr"))
o.f=A.u(p.h(0,"ti"))
o.r=A.u(p.h(0,"bk"))
o.w=A.d(p.h(0,"lv"))
o.x=A.d(p.h(0,"rt"))
o.y=A.d(p.h(0,"gm"))
o.z=A.U(p.h(0,"on"))
o.Q=A.U(p.h(0,"sp"))
o.as=A.U(p.h(0,"lf"))
o.ax=A.U(p.h(0,"au"))
o.at=A.U(p.h(0,"rd"))
p=A.ko(p.h(0,"aw"))
o.ay=p===!0
g.push(o)}B.a.D(h,g)
k.sdt(A.aP(B.bs,A.u(a.h(0,"st")),t.f5))
k.ax=A.u(a.h(0,"gid"))
k.ay=A.d(a.h(0,"start"))+i
k.cx=A.d(a.h(0,"seq"))+1000
k.db=A.d(a.h(0,"cs"))+100
k.dy=A.d(a.h(0,"es"))+100
k.k1=A.d(a.h(0,"bots"))
k.id=A.d(a.h(0,"next"))+i
g=A.b([],t.s)
s=t.g.a(a.h(0,"ban"))
if(s==null)s=B.n
r=s.length
q=0
for(;q<s.length;s.length===r||(0,A.f)(s),++q)g.push(A.u(s[q]))
k.ch.D(0,g)
for(g=h.length,q=0;q<g;++q)h[q].ch=j
if(a.h(0,"state")!=null){n=A.lw(l.a(a.h(0,"state")))
n.CW+=i
n.cx+=i
for(l=n.b,h=l.length,q=0;q<h;++q){m=l[q]
g=m.y
if(g>0)m.y=g+i}k.at=A.j3(n,k.f)}return k},
nz(a){return A.nF(a,$.l1(),t.ey.a(t.gQ.a(new A.iT())),null)},
aT:function aT(a,b){this.a=a
this.b=b},
aj:function aj(a,b,c){var _=this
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
hn:function hn(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){var _=this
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
hz:function hz(){},
hs:function hs(){},
ht:function ht(){},
hu:function hu(){},
hv:function hv(){},
hp:function hp(){},
ho:function ho(a){this.a=a},
hr:function hr(){},
hq:function hq(a){this.a=a},
hy:function hy(){},
hw:function hw(){},
hx:function hx(a){this.a=a},
iT:function iT(){},
bQ(a,b){var s,r,q,p,o,n,m,l,k,j=null,i="notPlayable"
if(b.length===0)return"empty"
s=A.j(b)
if(new A.y(b,s.i("c(1)").a(new A.ix()),s.i("y<1,c>")).an(0).a!==b.length)return"duplicate"
r=a.e
if(r!=null&&r.a!==0&&!B.a.E(b,new A.iy(r)))return"mustUseDrawn"
q=a.a
A:{p=q.a.c
if(B.l===p||B.o===p)return A.ks(a,b)
if(B.r===p)return A.my(a,b)
if(B.w===p||B.p===p||B.t===p||B.u===p||B.q===p||B.v===p||B.x===p)return i
break A}o=B.a.gm(b)
if(B.a.E(b,new A.iz())){if(b.length>1)return"powerAlone"
if(a.d)return"silence"
if(a.b.length>1&&!q.ax)return"powerInCombo"
return j}if(b.length>q.at)return"comboTooBig"
if(B.a.E(b,new A.iA(o)))return"comboMixed"
s=a.b
n=J.a8(s)
if(n.gC(s))return j
if(b.length!==s.length)return"comboSize"
m=n.gI(s)
n=o.c
l=m.c
k=a.a8(n)>a.a8(l)
if(s.length>1)return k?j:"comboHigher"
if(q.Q&&k)return j
if(q.z&&o.b==m.b)return j
if(q.as&&n===l)return j
return i},
cJ(a){var s
if(a.f!=null){switch(a.c){case 2:s=B.aM
break
case 7:s=B.aj
break
case 8:s=B.ai
break
case 10:s=B.aL
break
case 14:s=B.al
break
default:s=B.ak
break}return s}s=a.e
switch(s){case B.a9:s=B.aj
break
case B.a8:s=B.al
break
case B.V:s=s!=null&&a.b==null
s=new A.aB(a.c,!1,!1,!1,s)
break
case B.a7:s=B.ai
break
case null:case void 0:s=B.ak
break
default:s=null}return s},
ks(a,b){var s,r,q,p,o,n=null,m="notPlayable"
if(b.length>1){if(a.a.a.c!==B.l)return"oneCard"
if(B.a.E(b,new A.ii(b)))return"sameNumber"
return B.a.E(b,new A.ij(a))?n:m}s=B.a.gm(b)
r=A.cJ(s)
q=a.r
if(q>0){p=r.a
if(p===0)return"debt"
if(p!==q)return"noMix"
return a.a.p2.t(0,B.J)?n:"debt"}q=a.b
p=J.a8(q)
if(p.gC(q)||r.e)return n
o=p.gI(q)
q=a.f
if(q>=0){p=s.b
p=p==null?n:p.a
if(p==null){p=s.f
p=p==null?n:p.a}if(p===q)return n}else if(s.b==o.b&&s.f==o.f)return n
if(s.e==o.e&&s.c===o.c)return n
return m},
my(a,b){var s,r
if(b.length>4)return"comboTooBig"
if(B.a.E(b,new A.ik(b)))return"comboMixed"
s=a.b
r=J.a8(s)
if(r.gC(s))return null
if(b.length!==s.length)return"comboSize"
return a.a8(B.a.gm(b).c)>=a.a8(r.gI(s).c)?null:"comboHigher"},
bp(a,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=A.b([],t.u),b=new A.iL(a,c)
for(s=a0.length,r=t.Y,q=0;q<a0.length;a0.length===s||(0,A.f)(a0),++q)b.$1(A.b([a0[q]],r))
s=a.a
p=s.a.c
o=p===B.l
if(o){n=A.z(t.S,t.v)
for(m=A.j(a0),l=m.i("k(1)").a(new A.iM()),k=B.a.gv(a0),m=new A.Z(k,l,m.i("Z<1>"));m.n();){l=k.gq()
j=l.c
i=n.h(0,j)
if(i==null){i=A.b([],r)
n.k(0,j,i)
j=i}else j=i
B.a.j(j,l)}for(m=n.$ti.i("ac<2>"),l=m.i("k(e.E)").a(new A.iN()),k=new A.ac(n,m).gv(0),m=new A.Z(k,l,m.i("Z<e.E>")),l=t.U;m.n();){j=k.gq()
h=J.jD(j,new A.iO(a))
if(h>=0){if(!(h<j.length))return A.a(j,h)
i=A.b([j[h]],r)
for(j=A.ly(j,0,l),g=J.ah(j.a),f=j.b,j=new A.b8(g,f,A.v(j).i("b8<1>"));j.n();){e=j.c
e=e>=0?new A.af(f+e,g.gq()):A.cL(A.as())
if(e.a!==h)i.push(e.b)}b.$1(i)}}}m=!1
if(!o)if(p!==B.o)if(s.at>1){p=a.b
p=J.aN(p)||p.length>1}else p=m
else p=m
else p=m
if(p){n=A.z(t.S,t.v)
for(p=A.j(a0),o=p.i("k(1)").a(new A.iP()),m=B.a.gv(a0),p=new A.Z(m,o,p.i("Z<1>"));p.n();){o=m.gq()
l=o.c
k=n.h(0,l)
if(k==null){k=A.b([],r)
n.k(0,l,k)
l=k}else l=k
B.a.j(l,o)}for(p=new A.bb(n,n.r,n.e,n.$ti.i("bb<2>")),o=a.b,m=t.t,l=J.a8(o),s=s.at;p.n();){k=p.d
if(l.gC(o)){j=A.b([],m)
for(h=2;h<=s;++h)j.push(h)
d=j}else d=A.b([o.length],m)
for(j=d.length,q=0;q<d.length;d.length===j||(0,A.f)(d),++q){h=d[q]
if(h<=k.length)A.ku(k,h,0,A.b([],r),b)}}}return c},
ku(a,b,c,d,e){var s,r
if(d.length===b){s=A.o(d,t.U)
e.$1(s)
return}for(r=c;r<a.length;){B.a.j(d,a[r]);++r
A.ku(a,b,r,d,e)
if(0>=d.length)return A.a(d,-1)
d.pop()}},
dL(a,b){var s
t.U.a(a)
A.d(b)
s=a.c
return a.f.a===b?100+B.a.O(B.a3,s):B.a.O(B.aw,s)},
jn(a,b){var s,r=a.f.a===b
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
dM(a){var s=a.f
if(s===B.F)s=1
else s=s===B.G&&a.c===12?13:0
return s},
iY(a,b,c){var s,r,q,p,o=new A.iZ(b,c,B.a.gm(a).f.a)
for(s=0,r=1;r<a.length;++r){q=o.$1(a[r])
if(!(s>=0&&s<a.length))return A.a(a,s)
p=o.$1(a[s])
if(typeof q!=="number")return q.bo()
if(typeof p!=="number")return A.bn(p)
if(q>p)s=r}return s},
kF(a,b,c){var s,r,q,p,o,n,m,l,k={}
if(b.length===0||c<0)return a
s=B.a.gm(b).f.a
r=t.Y
q=A.b([],r)
for(p=a.length,o=0;o<a.length;a.length===p||(0,A.f)(a),++o){n=a[o]
if(n.f.a===s)q.push(n)}r=A.b([],r)
for(p=a.length,o=0;o<a.length;a.length===p||(0,A.f)(a),++o){n=a[o]
if(n.f.a===c)r.push(n)}k.a=-1
for(p=b.length,o=0;m=b.length,o<m;b.length===p||(0,A.f)(b),++o){n=b[o]
if(n.f.a===c){m=k.a
l=B.a.O(B.a3,n.c)
k.a=Math.max(m,100+l)}}p=new A.iv(k,c)
if(s===c)return q.length===0?a:p.$1(q)
if(q.length!==0)return q
if(m>=2&&A.iY(b,c,A.jx())===b.length-2||r.length===0)return a
return p.$1(r)},
kG(a,b,c,d){var s,r,q,p,o=new A.iC()
if(b.length===0){if(d){s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.f)(a),++q){p=a[q]
if(p.f===B.a5&&p.c===2)s.push(p)}if(s.length!==0)return s}if(!c){s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.f)(a),++q){p=a[q]
if(p.f!==B.F)s.push(p)}if(s.length!==0)return s}return a}s=A.b([],t.Y)
for(r=a.length,q=0;q<a.length;a.length===r||(0,A.f)(a),++q){p=a[q]
if(p.f==B.a.gm(b).f)s.push(p)}if(s.length!==0)return s
if(d&&B.a.E(a,o)){s=A.j(a)
r=s.i("n<1>")
s=A.o(new A.n(a,s.i("k(1)").a(o),r),r.i("e.E"))
return s}return a},
nv(a){t.U.a(a)
return a.f!=null&&a.c===0},
nB(a){var s,r,q,p,o,n,m,l=A.b([],t.Y)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.f)(a),++r){q=a[r]
if(!(q.f!=null&&q.c===0))l.push(q)}if(l.length===0){l=A.b([],t.t)
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.f)(a),++r)l.push(0)
return l}if(B.a.a4(l,new A.iW(l))){s=A.b([],t.t)
for(p=a.length,r=0;r<a.length;a.length===p||(0,A.f)(a),++r)s.push(B.a.gm(l).c)
return s}o=J.jD(a,new A.iX())
if(!(o>=0&&o<a.length))return A.a(a,o)
n=a[o].c-o
l=A.b([],t.t)
for(m=0;m<a.length;++m)l.push(n+m)
return l},
dO(a){var s
if(a===1)s=1
else if(a===14)s=11
else s=a>=10?10:a
return s},
bP(a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3=null,a4=a5.length
if(a4<3||a4>14)return a3
a4=t.Y
s=A.b([],a4)
for(r=a5.length,q=0;q<a5.length;a5.length===r||(0,A.f)(a5),++q){p=a5[q]
if(p.f!=null&&p.c===0)s.push(p)}r=A.b([],a4)
for(o=a5.length,q=0;n=a5.length,q<n;a5.length===o||(0,A.f)(a5),++q){p=a5[q]
if(!(p.f!=null&&p.c===0))r.push(p)}o=r.length
if(o<2||s.length>o)return a3
if(n<=4&&B.a.a4(r,new A.io(r))){if(new A.y(r,t.ft.a(new A.ip()),t.eI).an(0).a!==r.length)return a3
a4=A.o(r,t.U)
B.a.D(a4,s)
return a4}if(!B.a.a4(r,new A.iq(r)))return a3
for(o=[!1,!0],n=o.length,m=t.U,q=0;q<n;++q){l=o[q]
if(l&&!B.a.E(r,new A.ir()))continue
k=new A.iu(l)
j=A.o(r,m)
B.a.R(j,new A.is(k))
i=A.j(j)
if(new A.y(j,i.i("c(1)").a(k),i.i("y<1,c>")).an(0).a!==j.length)continue
h=k.$1(B.a.gI(j))
g=k.$1(B.a.gm(j))
if(typeof h!=="number")return h.bp()
if(typeof g!=="number")return A.bn(g)
f=h-g+1-j.length
h=s.length
if(f>h)continue
e=h-f
d=k.$1(B.a.gm(j))
c=k.$1(B.a.gI(j))
b=Math.min(e,(l?13:14)-c)
c+=b
d-=e-b
if(d<1)continue
a=A.b([],a4)
for(a4=i.i("k(1)"),i=i.i("n<1>"),a0=d,a1=0;a0<=c;++a0){r=A.d0(new A.n(j,a4.a(new A.it(k,a0)),i),m)
if(r==null){a2=a1+1
if(!(a1<s.length))return A.a(s,a1)
r=s[a1]
a1=a2}B.a.j(a,r)}return a}return a3},
iU(a){return B.a.a_(A.nB(a),0,new A.iV(),t.S)},
bS(a,b){var s,r,q
if(b<0||b>=7)return-1
for(s=a.length,r=5;r>=0;--r){if(!(r<s))return A.a(a,r)
q=a[r]
if(!(b>=0&&b<q.length))return A.a(q,b)
if(q[b]===0)return r}return-1},
jw(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!(b>=0&&b<a.length))return A.a(a,b)
s=a[b]
if(!(c>=0&&c<s.length))return A.a(s,c)
r=s[c]
if(r===0)return B.au
for(s=t.n,q=0;q<4;++q){p=B.at[q]
o=p.a
n=p.b
m=A.b([new A.af(b,c)],s)
for(l=0;l<2;++l){k=B.bn[l]
p=o*k
j=b+p
i=n*k
h=c+i
for(;;){g=!1
if(j>=0)if(j<6)if(h>=0)if(h<7){if(!(j<a.length))return A.a(a,j)
g=a[j]
if(!(h<g.length))return A.a(g,h)
g=g[h]===r}if(!g)break
B.a.j(m,new A.af(j,h))
j+=p
h+=i}}if(m.length>=4)return m}return B.au},
cm:function cm(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
ix:function ix(){},
iy:function iy(a){this.a=a},
iz:function iz(){},
iA:function iA(a){this.a=a},
aB:function aB(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
ii:function ii(a){this.a=a},
ij:function ij(a){this.a=a},
ik:function ik(a){this.a=a},
iL:function iL(a,b){this.a=a
this.b=b},
iM:function iM(){},
iN:function iN(){},
iO:function iO(a){this.a=a},
iP:function iP(){},
iZ:function iZ(a,b,c){this.a=a
this.b=b
this.c=c},
iv:function iv(a,b){this.a=a
this.b=b},
iC:function iC(){},
iW:function iW(a){this.a=a},
iX:function iX(){},
io:function io(a){this.a=a},
ip:function ip(){},
iq:function iq(a){this.a=a},
ir:function ir(){},
iu:function iu(a){this.a=a},
is:function is(a){this.a=a},
it:function it(a,b){this.a=a
this.b=b},
iV:function iV(){},
jY(a){var s,r,q,p
if(0>=a.length)return A.a(a,0)
s=A.aP(B.K,A.u(a[0]),t.a)
r=a.length
if(1>=r)return A.a(a,1)
q=A.d(a[1])
if(2>=r)return A.a(a,2)
p=A.d(a[2])
if(3>=r)return A.a(a,3)
return new A.bA(s,q,p,A.d(a[3]))},
O(a){var s,r,q,p=A.b([],t.t)
t.g.a(a)
s=a==null?B.n:a
r=s.length
q=0
for(;q<s.length;s.length===r||(0,A.f)(s),++q)p.push(A.d(s[q]))
return p},
j4(a,b){var s=t.Y,r=t.u,q=t.S,p=t.p,o=t.t
return new A.f8(a,b,A.b([],s),A.b([],s),A.b([],r),A.C(q),A.C(q),B.h,A.b([],p),A.b([],o),A.b([],o),A.b([],o),A.b([],r),A.C(q),A.C(q),A.b([],p),A.b([],o),A.b([],o),A.z(t.N,q))},
lw(a){var s,r,q,p,o,n,m,l,k,j,i,h=null,g=t.f,f=A.dp(g.a(a.h(0,"cfg"))),e=A.b([],t.c)
for(s=t.j,r=s.a(a.h(0,"pl")),q=r.length,p=t.N,o=t.S,n=t.Y,m=t.fF,l=0;l<r.length;r.length===q||(0,A.f)(r),++l){k=g.a(r[l])
j=new A.aH(A.u(k.h(0,"id")),A.d(k.h(0,"tm")),A.b([],n),A.z(p,o))
j.sak(A.b6(k.h(0,"hand")))
j.d=A.d(k.h(0,"rank"))
j.e=A.d(k.h(0,"el"))
j.f=A.d(k.h(0,"pts"))
j.r=A.d(k.h(0,"f"))
j.w=A.d(k.h(0,"lr"))
j.x=A.U(k.h(0,"pc"))
j.y=A.d(k.h(0,"w"))
j.z=A.d(k.h(0,"fr"))
j.Q=A.d(k.h(0,"to"))
i=A.z(p,o)
k=m.a(k.h(0,"st"))
k=k==null?h:k.aQ(0,p,o)
if(k!=null)i.D(0,k)
j.sds(i)
e.push(j)}g=A.j4(f,e)
g.saj(A.b6(a.h(0,"draw")))
g.saq(A.b6(a.h(0,"disc")))
f=t.u
e=A.b([],f)
r=t.g
q=r.a(a.h(0,"pile"))
if(q==null)q=B.n
n=q.length
l=0
for(;l<q.length;q.length===n||(0,A.f)(q),++l)e.push(A.b6(q[l]))
g.saw(e)
g.f=a.h(0,"top")==null?h:A.eM(A.u(a.h(0,"top")))
g.r=A.d(a.h(0,"cur"))
g.w=A.d(a.h(0,"dir"))
g.x=A.d(a.h(0,"last"))
e=A.O(a.h(0,"passed"))
g.sag(A.at(e,A.j(e).c))
e=A.O(a.h(0,"drawn"))
g.sar(A.at(e,A.j(e).c))
g.seP(A.aP(B.as,A.u(a.h(0,"ph")),t.R))
g.as=a.h(0,"pend")==null?h:A.jY(s.a(a.h(0,"pend")))
e=t.p
s=A.b([],e)
q=r.a(a.h(0,"ex"))
if(q==null)q=B.n
n=q.length
l=0
for(;l<q.length;q.length===n||(0,A.f)(q),++l)s.push(A.O(q[l]))
g.sbV(s)
g.ax=A.d(a.h(0,"r"))
g.ay=A.d(a.h(0,"tn"))
g.ch=A.d(a.h(0,"v"))
g.CW=A.d(a.h(0,"dl"))
g.cx=A.d(a.h(0,"rdl"))
g.cy=A.d(a.h(0,"rev"))
g.db=A.d(a.h(0,"sil"))
g.dx=A.d(a.h(0,"rush"))
g.dy=A.U(a.h(0,"dbl"))
g.fr=A.d(a.h(0,"ef"))
g.sbh(A.O(a.h(0,"ord")))
g.sd5(A.O(a.h(0,"fall")))
s=A.a9(a.h(0,"ask"))
g.go=s==null?-1:s
s=A.a9(a.h(0,"debt"))
g.id=s==null?0:s
s=A.a9(a.h(0,"dv"))
g.k1=s==null?0:s
s=A.a9(a.h(0,"clm"))
g.k2=s==null?0:s
g.sd4(A.O(a.h(0,"dead")))
f=A.b([],f)
s=r.a(a.h(0,"fr"))
if(s==null)s=B.n
q=s.length
l=0
for(;l<s.length;s.length===q||(0,A.f)(s),++l)f.push(A.b6(s[l]))
g.sb_(f)
f=A.O(a.h(0,"fd"))
g.saZ(A.at(f,A.j(f).c))
f=A.O(a.h(0,"wt"))
g.sb0(A.at(f,A.j(f).c))
e=A.b([],e)
f=r.a(a.h(0,"hz"))
if(f==null)f=B.n
s=f.length
l=0
for(;l<f.length;f.length===s||(0,A.f)(f),++l)e.push(A.O(f[l]))
g.sbe(e)
f=A.a9(a.h(0,"die"))
g.p3=f==null?0:f
g.saE(A.O(a.h(0,"sc")))
g.sbc(A.O(a.h(0,"dp")))
f=A.z(p,o)
m=m.a(a.h(0,"inf"))
e=m==null?h:m.aQ(0,p,o)
if(e!=null)f.D(0,e)
g.sd6(f)
return g},
j5(c5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0=null,c1=A.d(c5.h(0,"me")),c2=t.f,c3=A.dp(c2.a(c5.h(0,"cfg"))),c4=A.b([],t.cO)
for(s=t.j,r=s.a(c5.h(0,"pl")),q=r.length,p=t.N,o=t.S,n=t.fF,m=0;m<r.length;r.length===q||(0,A.f)(r),++m){l=c2.a(r[m])
k=A.u(l.h(0,"id"))
j=A.d(l.h(0,"tm"))
i=A.d(l.h(0,"n"))
h=A.d(l.h(0,"rank"))
g=A.d(l.h(0,"el"))
f=A.d(l.h(0,"pts"))
e=A.d(l.h(0,"f"))
d=A.d(l.h(0,"lr"))
A.U(l.h(0,"w"))
l=n.a(l.h(0,"st"))
l=l==null?c0:l.aQ(0,p,o)
if(l!=null)A.z(p,o).D(0,l)
c4.push(new A.bf(k,j,i,h,g,f,e,d))}c2=A.b6(c5.h(0,"hand"))
r=A.d(c5.h(0,"draw"))
q=A.b6(c5.h(0,"seen"))
l=A.b([],t.u)
k=t.g
j=k.a(c5.h(0,"pile"))
if(j==null)j=B.n
i=j.length
m=0
for(;m<j.length;j.length===i||(0,A.f)(j),++m)l.push(A.b6(j[m]))
if(c5.h(0,"top")!=null)A.eM(A.u(c5.h(0,"top")))
j=A.d(c5.h(0,"cur"))
i=A.d(c5.h(0,"dir"))
h=A.d(c5.h(0,"last"))
g=A.O(c5.h(0,"passed"))
g=A.at(g,A.j(g).c)
f=A.O(c5.h(0,"drawn"))
f=A.at(f,A.j(f).c)
e=A.U(c5.h(0,"drew"))
A.U(c5.h(0,"pc"))
d=A.aP(B.as,A.u(c5.h(0,"ph")),t.R)
c=c5.h(0,"pend")==null?c0:A.jY(s.a(c5.h(0,"pend")))
b=t.p
a=A.b([],b)
a0=k.a(c5.h(0,"ex"))
if(a0==null)a0=B.n
a1=a0.length
m=0
for(;m<a0.length;a0.length===a1||(0,A.f)(a0),++m)a.push(A.O(a0[m]))
a0=A.d(c5.h(0,"r"))
a1=A.d(c5.h(0,"tn"))
A.d(c5.h(0,"v"))
A.d(c5.h(0,"left"))
A.d(c5.h(0,"rleft"))
a2=A.d(c5.h(0,"rev"))
a3=A.d(c5.h(0,"sil"))
A.d(c5.h(0,"rush"))
a4=A.U(c5.h(0,"dbl"))
a5=A.O(c5.h(0,"ord"))
A.O(c5.h(0,"fall"))
a6=A.a9(c5.h(0,"ask"))
if(a6==null)a6=-1
a7=A.a9(c5.h(0,"debt"))
if(a7==null)a7=0
a8=A.a9(c5.h(0,"dv"))
if(a8==null)a8=0
a9=A.a9(c5.h(0,"clm"))
if(a9==null)a9=0
A.O(c5.h(0,"dead"))
b0=A.O(c5.h(0,"sz"))
b1=A.b([],t.fq)
b2=k.a(c5.h(0,"fr"))
if(b2==null)b2=B.n
b3=b2.length
b4=t.bS
m=0
for(;m<b2.length;b2.length===b3||(0,A.f)(b2),++m){b5=b2[m]
b6=A.b([],b4)
for(s.a(b5),b7=b5.length,b8=0;b8<b5.length;b5.length===b7||(0,A.f)(b5),++b8){b9=A.u(b5[b8])
b6.push(b9.length===0?c0:A.eM(b9))}b1.push(b6)}s=A.O(c5.h(0,"wt"))
s=A.at(s,A.j(s).c)
b=A.b([],b)
k=k.a(c5.h(0,"hz"))
if(k==null)k=B.n
b2=k.length
m=0
for(;m<k.length;k.length===b2||(0,A.f)(k),++m)b.push(A.O(k[m]))
k=A.a9(c5.h(0,"die"))
if(k==null)k=0
A.O(c5.h(0,"sc"))
A.O(c5.h(0,"dp"))
b2=A.z(p,o)
n=n.a(c5.h(0,"inf"))
p=n==null?c0:n.aQ(0,p,o)
if(p!=null)b2.D(0,p)
return new A.fa(c1,c3,c4,c2,r,q,l,j,i,h,g,f,e,d,c,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,s,b,k,b2)},
au:function au(a,b){this.a=a
this.b=b},
aH:function aH(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.w=_.r=_.f=_.e=_.d=0
_.x=!1
_.Q=_.z=_.y=0
_.as=d},
bA:function bA(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
f8:function f8(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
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
f9:function f9(a){this.a=a},
bf:function bf(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
fa:function fa(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2){var _=this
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
fb:function fb(a){this.a=a},
h:function h(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h},
nx(){var s,r,q={}
q.a=null
s=A.ig(v.G.self)
q=new A.iQ(q,new A.iR())
if(typeof q=="function")A.cL(A.bT("Attempting to rewrap a JS function."))
r=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.mx,q)
r[$.jy()]=q
s.onmessage=r},
iR:function iR(){},
iQ:function iQ(a,b){this.a=a
this.b=b},
kO(a){return v.mangledGlobalNames[a]},
nH(a){throw A.L(A.jS(a),new Error())},
dP(){throw A.L(A.lJ(""),new Error())},
nJ(){throw A.L(A.lI(""),new Error())},
nI(){throw A.L(A.jS(""),new Error())},
mx(a,b,c){t.Z.a(a)
if(A.d(c)>=1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.j8.prototype={}
J.d_.prototype={
a1(a,b){return a===b},
gK(a){return A.cg(a)},
p(a){return"Instance of '"+A.dk(a)+"'"},
gP(a){return A.aM(A.jj(this))}}
J.d2.prototype={
p(a){return String(a)},
gK(a){return a?519018:218159},
gP(a){return A.aM(t.y)},
$iB:1,
$ik:1}
J.c1.prototype={
a1(a,b){return null==b},
p(a){return"null"},
gK(a){return 0},
$iB:1}
J.c2.prototype={$iJ:1}
J.aQ.prototype={
gK(a){return 0},
p(a){return String(a)}}
J.di.prototype={}
J.bF.prototype={}
J.aF.prototype={
p(a){var s=a[$.kQ()]
if(s==null)s=a[$.jy()]
if(s==null)return this.dz(a)
return"JavaScript function for "+J.b0(s)},
$iaD:1}
J.bw.prototype={
gK(a){return 0},
p(a){return String(a)}}
J.bx.prototype={
gK(a){return 0},
p(a){return String(a)}}
J.r.prototype={
j(a,b){A.j(a).c.a(b)
a.$flags&1&&A.W(a,29)
a.push(b)},
T(a,b){a.$flags&1&&A.W(a,"removeAt",1)
if(b<0||b>=a.length)throw A.i(A.k1(b,null))
return a.splice(b,1)[0]},
eR(a){a.$flags&1&&A.W(a,"removeLast",1)
if(a.length===0)throw A.i(A.iD(a,-1))
return a.pop()},
S(a,b){var s
a.$flags&1&&A.W(a,"remove",1)
for(s=0;s<a.length;++s)if(J.M(a[s],b)){a.splice(s,1)
return!0}return!1},
am(a,b){A.j(a).i("k(1)").a(b)
a.$flags&1&&A.W(a,16)
this.cK(a,b,!0)},
cK(a,b,c){var s,r,q,p,o
A.j(a).i("k(1)").a(b)
s=[]
r=a.length
for(q=0;q<r;++q){p=a[q]
if(!b.$1(p))s.push(p)
if(a.length!==r)throw A.i(A.I(a))}o=s.length
if(o===r)return
this.sl(a,o)
for(q=0;q<s.length;++q)a[q]=s[q]},
D(a,b){var s
A.j(a).i("e<1>").a(b)
a.$flags&1&&A.W(a,"addAll",2)
if(Array.isArray(b)){this.dG(a,b)
return}for(s=J.ah(b);s.n();)a.push(s.gq())},
dG(a,b){var s,r
t.b.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.i(A.I(a))
for(r=0;r<s;++r)a.push(b[r])},
aC(a){a.$flags&1&&A.W(a,"clear","clear")
a.length=0},
U(a,b){var s,r
A.j(a).i("~(1)").a(b)
s=a.length
for(r=0;r<s;++r){b.$1(a[r])
if(a.length!==s)throw A.i(A.I(a))}},
da(a,b,c){var s=A.j(a)
return new A.y(a,s.L(c).i("1(2)").a(b),s.i("@<1>").L(c).i("y<1,2>"))},
au(a,b){var s,r=A.am(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)this.k(r,s,A.w(a[s]))
return r.join(b)},
a6(a,b){var s,r,q
A.j(a).i("1(1,1)").a(b)
s=a.length
if(s===0)throw A.i(A.as())
if(0>=s)return A.a(a,0)
r=a[0]
for(q=1;q<s;++q){r=b.$2(r,a[q])
if(s!==a.length)throw A.i(A.I(a))}return r},
a_(a,b,c,d){var s,r,q
d.a(b)
A.j(a).L(d).i("1(1,2)").a(c)
s=a.length
for(r=b,q=0;q<s;++q){r=c.$2(r,a[q])
if(a.length!==s)throw A.i(A.I(a))}return r},
bd(a,b){var s,r,q
A.j(a).i("k(1)").a(b)
s=a.length
for(r=0;r<s;++r){q=a[r]
if(b.$1(q))return q
if(a.length!==s)throw A.i(A.I(a))}throw A.i(A.as())},
M(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
du(a,b){var s
if(b<0||b>a.length)throw A.i(A.aS(b,0,a.length,"start",null))
s=a.length
if(b===s)return A.b([],A.j(a))
return A.b(a.slice(b,s),A.j(a))},
gm(a){if(a.length>0)return a[0]
throw A.i(A.as())},
gI(a){var s=a.length
if(s>0)return a[s-1]
throw A.i(A.as())},
c3(a,b,c,d,e){var s,r,q,p
A.j(a).i("e<1>").a(d)
a.$flags&2&&A.W(a,5)
A.je(b,c,a.length)
s=c-b
if(s===0)return
A.dm(e,"skipCount")
r=d
if(e+s>r.length)throw A.i(A.lC())
if(e<b)for(q=s-1;q>=0;--q){p=e+q
if(!(p<r.length))return A.a(r,p)
a[b+q]=r[p]}else for(q=0;q<s;++q){p=e+q
if(!(p<r.length))return A.a(r,p)
a[b+q]=r[p]}},
dl(a,b,c,d){return this.c3(a,b,c,d,0)},
E(a,b){var s,r
A.j(a).i("k(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.i(A.I(a))}return!1},
a4(a,b){var s,r
A.j(a).i("k(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(!b.$1(a[r]))return!1
if(a.length!==s)throw A.i(A.I(a))}return!0},
R(a,b){var s,r,q,p,o,n=A.j(a)
n.i("c(1,1)?").a(b)
a.$flags&2&&A.W(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.mK()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.bo()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.cI(b,2))
if(p>0)this.ea(a,p)},
dn(a){return this.R(a,null)},
ea(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
a7(a,b){var s,r,q,p
a.$flags&2&&A.W(a,"shuffle")
if(b==null)b=B.aK
s=a.length
while(s>1){r=b.A(s);--s
q=a.length
if(!(s<q))return A.a(a,s)
p=a[s]
if(!(r>=0&&r<q))return A.a(a,r)
a[s]=a[r]
a[r]=p}},
O(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return A.a(a,s)
if(J.M(a[s],b))return s}return-1},
t(a,b){var s
for(s=0;s<a.length;++s)if(J.M(a[s],b))return!0
return!1},
gC(a){return a.length===0},
gd7(a){return a.length!==0},
p(a){return A.j6(a,"[","]")},
an(a){return A.at(a,A.j(a).c)},
gv(a){return new J.b1(a,a.length,A.j(a).i("b1<1>"))},
gK(a){return A.cg(a)},
gl(a){return a.length},
sl(a,b){a.$flags&1&&A.W(a,"set length","change the length of")
if(b>a.length)A.j(a).c.a(null)
a.length=b},
k(a,b,c){A.j(a).c.a(c)
a.$flags&2&&A.W(a)
if(!(b>=0&&b<a.length))throw A.i(A.iD(a,b))
a[b]=c},
V(a,b){var s
A.j(a).i("k(1)").a(b)
if(0>=a.length)return-1
for(s=0;s<a.length;++s)if(b.$1(a[s]))return s
return-1},
eK(a,b){var s,r
A.j(a).i("k(1)").a(b)
s=a.length-1
if(s<0)return-1
for(r=s;r>=0;--r){if(!(r<a.length))return A.a(a,r)
if(b.$1(a[r]))return r}return-1},
$it:1,
$ie:1,
$ip:1}
J.d1.prototype={
eZ(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.dk(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.fi.prototype={}
J.b1.prototype={
gq(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.f(q)
throw A.i(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iF:1}
J.bv.prototype={
H(a,b){var s
A.kq(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gbY(b)
if(this.gbY(a)===s)return 0
if(this.gbY(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gbY(a){return a===0?1/a<0:a<0},
es(a){var s,r
if(a>=0){if(a<=2147483647){s=a|0
return a===s?s:s+1}}else if(a>=-2147483648)return a|0
r=Math.ceil(a)
if(isFinite(r))return r
throw A.i(A.bG(""+a+".ceil()"))},
aR(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.i(A.bG(""+a+".round()"))},
bU(a,b,c){if(B.d.H(b,c)>0)throw A.i(A.kD(b))
if(this.H(a,b)<0)return b
if(this.H(a,c)>0)return c
return a},
p(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gK(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
B(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
bq(a,b){if((a|0)===a)if(b>=1)return a/b|0
return this.cU(a,b)},
b7(a,b){return(a|0)===a?a/b|0:this.cU(a,b)},
cU(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.i(A.bG("Result of truncating division is "+A.w(s)+": "+A.w(a)+" ~/ "+b))},
cQ(a,b){var s
if(a>0)s=this.eg(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
eg(a,b){return b>31?0:a>>>b},
gP(a){return A.aM(t.H)},
$ial:1,
$ix:1,
$ia1:1}
J.c0.prototype={
gP(a){return A.aM(t.S)},
$iB:1,
$ic:1}
J.d3.prototype={
gP(a){return A.aM(t.i)},
$iB:1}
J.b9.prototype={
dr(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
a2(a,b,c){return a.substring(b,A.je(b,c,a.length))},
aS(a,b){return this.a2(a,b,null)},
dg(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.lG(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.lH(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
b1(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.i(B.aJ)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
eO(a,b,c){var s=b-a.length
if(s<=0)return a
return this.b1(c,s)+a},
O(a,b){var s=a.indexOf(b,0)
return s},
H(a,b){var s
A.u(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
p(a){return a},
gK(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gP(a){return A.aM(t.N)},
gl(a){return a.length},
$iB:1,
$ial:1,
$ih6:1,
$im:1}
A.bH.prototype={
gv(a){var s=this.a
return new A.bV(s.gv(s),A.v(this).i("bV<1,2>"))},
gl(a){var s=this.a
return s.gl(s)},
gC(a){var s=this.a
return s.gC(s)},
p(a){return this.a.p(0)}}
A.bV.prototype={
n(){return this.a.n()},
gq(){return this.$ti.y[1].a(this.a.gq())},
$iF:1}
A.b2.prototype={}
A.ct.prototype={$it:1}
A.b3.prototype={
aQ(a,b,c){return new A.b3(this.a,this.$ti.i("@<1,2>").L(b).L(c).i("b3<1,2,3,4>"))},
h(a,b){return this.$ti.i("4?").a(this.a.h(0,b))},
U(a,b){this.a.U(0,new A.ee(this,this.$ti.i("~(3,4)").a(b)))},
gad(){var s=this.$ti
return A.lb(this.a.gad(),s.c,s.y[2])},
gl(a){var s=this.a
return s.gl(s)},
gC(a){var s=this.a
return s.gC(s)}}
A.ee.prototype={
$2(a,b){var s=this.a.$ti
s.c.a(a)
s.y[1].a(b)
this.b.$2(s.y[2].a(a),s.y[3].a(b))},
$S(){return this.a.$ti.i("~(1,2)")}}
A.by.prototype={
p(a){return"LateInitializationError: "+this.a}}
A.hN.prototype={}
A.t.prototype={}
A.K.prototype={
gv(a){var s=this
return new A.bc(s,s.gl(s),A.v(s).i("bc<K.E>"))},
gC(a){return this.gl(this)===0},
au(a,b){var s,r,q,p=this,o=p.gl(p)
if(b.length!==0){if(o===0)return""
s=A.w(p.M(0,0))
if(o!==p.gl(p))throw A.i(A.I(p))
for(r=s,q=1;q<o;++q){r=r+b+A.w(p.M(0,q))
if(o!==p.gl(p))throw A.i(A.I(p))}return r.charCodeAt(0)==0?r:r}else{for(q=0,r="";q<o;++q){r+=A.w(p.M(0,q))
if(o!==p.gl(p))throw A.i(A.I(p))}return r.charCodeAt(0)==0?r:r}},
d8(a){return this.au(0,"")},
a6(a,b){var s,r,q,p=this
A.v(p).i("K.E(K.E,K.E)").a(b)
s=p.gl(p)
if(s===0)throw A.i(A.as())
r=p.M(0,0)
for(q=1;q<s;++q){r=b.$2(r,p.M(0,q))
if(s!==p.gl(p))throw A.i(A.I(p))}return r},
an(a){var s,r=this,q=A.fo(A.v(r).i("K.E"))
for(s=0;s<r.gl(r);++s)q.j(0,r.M(0,s))
return q}}
A.cl.prototype={
gdO(){var s=J.b_(this.a),r=this.c
if(r==null||r>s)return s
return r},
geh(){var s=J.b_(this.a),r=this.b
if(r>s)return s
return r},
gl(a){var s,r=J.b_(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
M(a,b){var s=this,r=s.geh()+b
if(b<0||r>=s.gdO())throw A.i(A.fh(b,s.gl(0),s,"index"))
return J.j1(s.a,r)},
eY(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.a8(n),l=m.gl(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.jO(0,n):J.jN(0,n)}r=A.am(s,m.M(n,o),b,p.$ti.c)
for(q=1;q<s;++q){B.a.k(r,q,m.M(n,o+q))
if(m.gl(n)<l)throw A.i(A.I(p))}return r},
bj(a){return this.eY(0,!0)}}
A.bc.prototype={
gq(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s,r=this,q=r.a,p=J.a8(q),o=p.gl(q)
if(r.b!==o)throw A.i(A.I(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.M(q,s);++r.c
return!0},
$iF:1}
A.bd.prototype={
gv(a){return new A.c7(J.ah(this.a),this.b,A.v(this).i("c7<1,2>"))},
gl(a){return J.b_(this.a)},
gC(a){return J.aN(this.a)}}
A.b5.prototype={$it:1}
A.c7.prototype={
n(){var s=this,r=s.b
if(r.n()){s.a=s.c.$1(r.gq())
return!0}s.a=null
return!1},
gq(){var s=this.a
return s==null?this.$ti.y[1].a(s):s},
$iF:1}
A.y.prototype={
gl(a){return J.b_(this.a)},
M(a,b){return this.b.$1(J.j1(this.a,b))}}
A.n.prototype={
gv(a){return new A.Z(J.ah(this.a),this.b,this.$ti.i("Z<1>"))}}
A.Z.prototype={
n(){var s,r
for(s=this.a,r=this.b;s.n();)if(r.$1(s.gq()))return!0
return!1},
gq(){return this.a.gq()},
$iF:1}
A.co.prototype={
gv(a){return new A.bh(J.ah(this.a),this.b,this.$ti.i("bh<1>"))}}
A.bh.prototype={
n(){var s,r=this
if(r.c)return!1
s=r.a
if(!s.n()||!r.b.$1(s.gq())){r.c=!0
return!1}return!0},
gq(){if(this.c){this.$ti.c.a(null)
return null}return this.a.gq()},
$iF:1}
A.c_.prototype={
gl(a){return J.b_(this.a)},
gC(a){return J.aN(this.a)},
gv(a){return new A.b8(J.ah(this.a),this.b,A.v(this).i("b8<1>"))}}
A.bY.prototype={$it:1}
A.b8.prototype={
n(){if(++this.c>=0&&this.a.n())return!0
this.c=-2
return!1},
gq(){var s=this.c
return s>=0?new A.af(this.b+s,this.a.gq()):A.cL(A.as())},
$iF:1}
A.a3.prototype={}
A.bg.prototype={
gl(a){return this.a.length},
M(a,b){var s=this.a
return J.j1(s,s.length-1-b)}}
A.af.prototype={$r:"+(1,2)",$s:1}
A.bK.prototype={$r:"+(1,2,3)",$s:2}
A.bs.prototype={
aQ(a,b,c){var s=A.v(this)
return A.jU(this,s.c,s.y[1],b,c)},
gC(a){return this.gl(this)===0},
p(a){return A.jb(this)},
$iS:1}
A.bW.prototype={
gl(a){return this.b.length},
gco(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
bb(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
h(a,b){if(!this.bb(b))return null
return this.b[this.a[b]]},
U(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gco()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])},
gad(){return new A.cu(this.gco(),this.$ti.i("cu<1>"))}}
A.cu.prototype={
gl(a){return this.a.length},
gC(a){return 0===this.a.length},
gv(a){var s=this.a
return new A.aK(s,s.length,this.$ti.i("aK<1>"))}}
A.aK.prototype={
gq(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s=this,r=s.c
if(r>=s.b){s.d=null
return!1}s.d=s.a[r]
s.c=r+1
return!0},
$iF:1}
A.b7.prototype={
aK(){var s=this,r=s.$map
if(r==null){r=new A.ba(s.$ti.i("ba<1,2>"))
A.kH(s.a,r)
s.$map=r}return r},
h(a,b){return this.aK().h(0,b)},
U(a,b){this.$ti.i("~(1,2)").a(b)
this.aK().U(0,b)},
gad(){var s=this.aK()
return new A.ab(s,A.v(s).i("ab<1>"))},
gl(a){return this.aK().a}}
A.bt.prototype={
j(a,b){A.v(this).c.a(b)
A.lh()}}
A.aC.prototype={
gl(a){return this.b},
gC(a){return this.b===0},
gv(a){var s,r=this,q=r.$keys
if(q==null){q=Object.keys(r.a)
r.$keys=q}s=q
return new A.aK(s,s.length,r.$ti.i("aK<1>"))},
t(a,b){if(typeof b!="string")return!1
if("__proto__"===b)return!1
return this.a.hasOwnProperty(b)}}
A.aE.prototype={
gl(a){return this.a.length},
gC(a){return this.a.length===0},
gv(a){var s=this.a
return new A.aK(s,s.length,this.$ti.i("aK<1>"))},
aK(){var s,r,q,p,o=this,n=o.$map
if(n==null){n=new A.ba(o.$ti.i("ba<1,1>"))
for(s=o.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q){p=s[q]
n.k(0,p,p)}o.$map=n}return n},
t(a,b){return this.aK().bb(b)}}
A.cZ.prototype={
a1(a,b){if(b==null)return!1
return b instanceof A.bu&&this.a.a1(0,b.a)&&A.jq(this)===A.jq(b)},
gK(a){return A.h5(this.a,A.jq(this),B.i,B.i,B.i,B.i)},
p(a){var s=B.a.au([A.aM(this.$ti.c)],", ")
return this.a.p(0)+" with "+("<"+s+">")}}
A.bu.prototype={
$2(a,b){return this.a.$1$2(a,b,this.$ti.y[0])},
$S(){return A.nu(A.iB(this.a),this.$ti)}}
A.cj.prototype={}
A.hU.prototype={
ae(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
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
A.cf.prototype={
p(a){return"Null check operator used on a null value"}}
A.d5.prototype={
p(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.dw.prototype={
p(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.h4.prototype={
p(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.cA.prototype={
p(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$ik6:1}
A.a2.prototype={
p(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.kP(r==null?"unknown":r)+"'"},
$iaD:1,
gf3(){return this},
$C:"$1",
$R:1,
$D:null}
A.cS.prototype={$C:"$0",$R:0}
A.cT.prototype={$C:"$2",$R:2}
A.dt.prototype={}
A.dr.prototype={
p(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.kP(s)+"'"}}
A.br.prototype={
a1(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.br))return!1
return this.$_target===b.$_target&&this.a===b.a},
gK(a){return(A.jv(this.a)^A.cg(this.$_target))>>>0},
p(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.dk(this.a)+"'")}}
A.dq.prototype={
p(a){return"RuntimeError: "+this.a}}
A.aG.prototype={
gl(a){return this.a},
gC(a){return this.a===0},
gad(){return new A.ab(this,A.v(this).i("ab<1>"))},
bb(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.eI(a)},
eI(a){var s=this.d
if(s==null)return!1
return this.bf(this.cl(s,a),a)>=0},
D(a,b){A.v(this).i("S<1,2>").a(b).U(0,new A.fj(this))},
h(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.eJ(b)},
eJ(a){var s,r,q=this.d
if(q==null)return null
s=this.cl(q,a)
r=this.bf(s,a)
if(r<0)return null
return s[r].b},
k(a,b,c){var s,r,q,p,o,n,m=this,l=A.v(m)
l.c.a(b)
l.y[1].a(c)
if(typeof b=="string"){s=m.b
m.c5(s==null?m.b=m.bM():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=m.c
m.c5(r==null?m.c=m.bM():r,b,c)}else{q=m.d
if(q==null)q=m.d=m.bM()
p=m.bW(b)
o=q[p]
if(o==null)q[p]=[m.bs(b,c)]
else{n=m.bf(o,b)
if(n>=0)o[n].b=c
else o.push(m.bs(b,c))}}},
de(a,b){var s,r,q=this,p=A.v(q)
p.c.a(a)
p.i("2()").a(b)
if(q.bb(a)){s=q.h(0,a)
return s==null?p.y[1].a(s):s}r=b.$0()
q.k(0,a,r)
return r},
S(a,b){var s=this.e9(this.b,b)
return s},
aC(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.br()}},
U(a,b){var s,r,q=this
A.v(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.i(A.I(q))
s=s.c}},
c5(a,b,c){var s,r=A.v(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.bs(b,c)
else s.b=c},
e9(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.ej(s)
delete a[b]
return s.b},
br(){this.r=this.r+1&1073741823},
bs(a,b){var s=this,r=A.v(s),q=new A.fn(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.br()
return q},
ej(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.br()},
bW(a){return J.H(a)&1073741823},
cl(a,b){return a[this.bW(b)]},
bf(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.M(a[r].a,b))return r
return-1},
p(a){return A.jb(this)},
bM(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ija:1}
A.fj.prototype={
$2(a,b){var s=this.a,r=A.v(s)
s.k(0,r.c.a(a),r.y[1].a(b))},
$S(){return A.v(this.a).i("~(1,2)")}}
A.fn.prototype={}
A.ab.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.c6(s,s.r,s.e,this.$ti.i("c6<1>"))}}
A.c6.prototype={
gq(){return this.d},
n(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.i(A.I(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iF:1}
A.ac.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.bb(s,s.r,s.e,this.$ti.i("bb<1>"))}}
A.bb.prototype={
gq(){return this.d},
n(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.i(A.I(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}},
$iF:1}
A.c4.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.c5(s,s.r,s.e,this.$ti.i("c5<1,2>"))}}
A.c5.prototype={
gq(){var s=this.d
s.toString
return s},
n(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.i(A.I(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.aR(s.a,s.b,r.$ti.i("aR<1,2>"))
r.c=s.c
return!0}},
$iF:1}
A.ba.prototype={
bW(a){return A.ne(a)&1073741823},
bf(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.M(a[r].a,b))return r
return-1}}
A.iH.prototype={
$1(a){return this.a(a)},
$S:20}
A.iI.prototype={
$2(a,b){return this.a(a,b)},
$S:51}
A.iJ.prototype={
$1(a){return this.a(A.u(a))},
$S:45}
A.aw.prototype={
p(a){return this.cW(!1)},
cW(a){var s,r,q,p,o,n=this.dS(),m=this.bG(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return A.a(m,q)
o=m[q]
l=a?l+A.k_(o):l+A.w(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
dS(){var s,r=this.$s
while($.i7.length<=r)B.a.j($.i7,null)
s=$.i7[r]
if(s==null){s=this.dM()
B.a.k($.i7,r,s)}return s},
dM(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=t.K,j=J.j7(l,k)
for(s=0;s<l;++s)j[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
B.a.k(j,q,r[s])}}j=A.lK(j,!1,k)
j.$flags=3
return j}}
A.bI.prototype={
bG(){return[this.a,this.b]},
a1(a,b){if(b==null)return!1
return b instanceof A.bI&&this.$s===b.$s&&J.M(this.a,b.a)&&J.M(this.b,b.b)},
gK(a){return A.h5(this.$s,this.a,this.b,B.i,B.i,B.i)}}
A.bJ.prototype={
bG(){return[this.a,this.b,this.c]},
a1(a,b){var s=this
if(b==null)return!1
return b instanceof A.bJ&&s.$s===b.$s&&J.M(s.a,b.a)&&J.M(s.b,b.b)&&J.M(s.c,b.c)},
gK(a){var s=this
return A.h5(s.$s,s.a,s.b,s.c,B.i,B.i)}}
A.d4.prototype={
p(a){return"RegExp/"+this.a+"/"+this.b.flags},
gcv(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.jQ(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
en(a,b){return new A.dx(this,b,0)},
dR(a,b){var s,r=this.gcv()
if(r==null)r=A.ih(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.dH(s)},
$ih6:1,
$ilV:1}
A.dH.prototype={
geD(){var s=this.b
return s.index+s[0].length},
h(a,b){var s=this.b
if(!(b<s.length))return A.a(s,b)
return s[b]},
$ic8:1,
$ici:1}
A.dx.prototype={
gv(a){return new A.cs(this.a,this.b,this.c)}}
A.cs.prototype={
gq(){var s=this.d
return s==null?t.D.a(s):s},
n(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.dR(l,s)
if(p!=null){m.d=p
o=p.geD()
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
$iF:1}
A.be.prototype={
gP(a){return B.bN},
d_(a,b,c){return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
$iB:1,
$ibe:1}
A.cc.prototype={
gd0(a){if(((a.$flags|0)&2)!==0)return new A.id(a.buffer)
else return a.buffer}}
A.id.prototype={
d_(a,b,c){var s=A.lL(this.a,b,c)
s.$flags=3
return s}}
A.c9.prototype={
gP(a){return B.bO},
$iB:1,
$ijI:1}
A.bz.prototype={
gl(a){return a.length},
$iaa:1}
A.ca.prototype={
k(a,b,c){A.kp(c)
a.$flags&2&&A.W(a)
A.kt(b,a,a.length)
a[b]=c},
$it:1,
$ie:1,
$ip:1}
A.cb.prototype={
k(a,b,c){A.d(c)
a.$flags&2&&A.W(a)
A.kt(b,a,a.length)
a[b]=c},
$it:1,
$ie:1,
$ip:1}
A.d9.prototype={
gP(a){return B.bP},
$iB:1}
A.da.prototype={
gP(a){return B.bQ},
$iB:1}
A.db.prototype={
gP(a){return B.bR},
$iB:1}
A.dc.prototype={
gP(a){return B.bS},
$iB:1}
A.dd.prototype={
gP(a){return B.bT},
$iB:1}
A.de.prototype={
gP(a){return B.bV},
$iB:1}
A.df.prototype={
gP(a){return B.bW},
$iB:1}
A.cd.prototype={
gP(a){return B.bX},
gl(a){return a.length},
$iB:1}
A.dg.prototype={
gP(a){return B.bY},
gl(a){return a.length},
$iB:1}
A.cv.prototype={}
A.cw.prototype={}
A.cx.prototype={}
A.cy.prototype={}
A.ao.prototype={
i(a){return A.cF(v.typeUniverse,this,a)},
L(a){return A.kl(v.typeUniverse,this,a)}}
A.dB.prototype={}
A.dJ.prototype={
p(a){return A.a7(this.a,null)}}
A.dA.prototype={
p(a){return this.a}}
A.bL.prototype={}
A.i_.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:44}
A.hZ.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:42}
A.i0.prototype={
$0(){this.a.$0()},
$S:14}
A.i1.prototype={
$0(){this.a.$0()},
$S:14}
A.cB.prototype={
dD(a,b){if(self.setTimeout!=null)self.setTimeout(A.cI(new A.ib(this,b),0),a)
else throw A.i(A.bG("`setTimeout()` not found."))},
dE(a,b){if(self.setTimeout!=null)self.setInterval(A.cI(new A.ia(this,a,Date.now(),b),0),a)
else throw A.i(A.bG("Periodic timer."))},
$idu:1}
A.ib.prototype={
$0(){this.a.c=1
this.b.$0()},
$S:13}
A.ia.prototype={
$0(){var s,r=this,q=r.a,p=q.c+1,o=r.b
if(o>0){s=Date.now()-r.c
if(s>(p+1)*o)p=B.d.bq(s,o)}q.c=p
r.d.$1(q)},
$S:14}
A.ap.prototype={
gq(){var s=this.b
return s==null?this.$ti.c.a(s):s},
ec(a,b){var s,r,q
a=A.d(a)
b=b
s=this.a
for(;;)try{r=s(this,a,b)
return r}catch(q){b=q
a=1}},
n(){var s,r,q,p,o=this,n=null,m=0
for(;;){s=o.d
if(s!=null)try{if(s.n()){o.b=s.gq()
return!0}else o.d=null}catch(r){n=r
m=1
o.d=null}q=o.ec(m,n)
if(1===q)return!0
if(0===q){o.b=null
p=o.e
if(p==null||p.length===0){o.a=A.kf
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
o.a=A.kf
throw n
return!1}if(0>=p.length)return A.a(p,-1)
o.a=p.pop()
m=1
continue}throw A.i(A.lY("sync*"))}return!1},
f6(a){var s,r,q=this
if(a instanceof A.bl){s=a.a()
r=q.e
if(r==null)r=q.e=[]
B.a.j(r,q.a)
q.a=s
return 2}else{q.d=J.ah(a)
return 2}},
$iF:1}
A.bl.prototype={
gv(a){return new A.ap(this.a(),this.$ti.i("ap<1>"))}}
A.dy.prototype={}
A.hW.prototype={
eT(a,b,c){var s,r,q,p,o=this
c.i("~(0)").a(a)
c.a(b)
try{q=o.cN(o,a,b,t.q,c)
return q}catch(p){s=A.j_(p)
r=A.kJ(p)
o.cn(o,s,r)}},
eq(a,b,c){return new A.hY(this,this.cJ(this,b.i("@<0>").L(c).i("1(2)").a(a),b,c),c,b)},
er(a,b){return new A.hX(this,this.cJ(this,b.i("~(0)").a(a),t.q,b),b)},
cn(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.n1(b,c)
return}r=s.gf1()
q=r.gf5()
p=$.bi
try{$.bi=q
s.eG(r,r.ge1(),a,b,c)
$.bi=p}catch(m){o=A.j_(m)
n=A.kJ(m)
$.bi=p
l=b===o?c:n
q.cn(r,o,l)}},
cN(a,b,c,d,e){var s,r,q
d.i("@<0>").L(e).i("1(2)").a(b)
e.a(c)
r=$.bi
if(r===a)return b.$1(c)
s=r
$.bi=a
try{r=b.$1(c)
return r}finally{$.bi=s}q=null.gf1()
return null.eG(q,q.ge1(),a,b,c)},
cJ(a,b,c,d){c.i("@<0>").L(d).i("1(2)").a(b)
return b},
cc(a,b,c){t.F.a(c)
if(B.W!==a)c=a.eq(c,t.q,t.aF)
return A.mj(b.a/1000|0,c)}}
A.hY.prototype={
$1(a){var s=this,r=s.c,q=s.a
return q.cN(q,s.b,r.a(a),s.d,r)},
$S(){return this.d.i("@<0>").L(this.c).i("1(2)")}}
A.hX.prototype={
$1(a){var s=this.c
return this.a.eT(this.b,s.a(a),s)},
$S(){return this.c.i("~(0)")}}
A.im.prototype={
$0(){A.lj(this.a,this.b)},
$S:13}
A.av.prototype={
gv(a){var s=this,r=new A.bj(s,s.r,A.v(s).i("bj<1>"))
r.c=s.e
return r},
gl(a){return this.a},
gC(a){return this.a===0},
t(a,b){var s,r
if(typeof b=="string"&&b!=="__proto__"){s=this.b
if(s==null)return!1
return t.O.a(s[b])!=null}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
if(r==null)return!1
return t.O.a(r[b])!=null}else return this.dN(b)},
dN(a){var s=this.d
if(s==null)return!1
return this.bF(s[this.bx(a)],a)>=0},
j(a,b){var s,r,q=this
A.v(q).c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.c7(s==null?q.b=A.jg():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.c7(r==null?q.c=A.jg():r,b)}else return q.dF(b)},
dF(a){var s,r,q,p=this
A.v(p).c.a(a)
s=p.d
if(s==null)s=p.d=A.jg()
r=p.bx(a)
q=s[r]
if(q==null)s[r]=[p.bN(a)]
else{if(p.bF(q,a)>=0)return!1
q.push(p.bN(a))}return!0},
S(a,b){if((b&1073741823)===b)return this.dK(this.c,b)
else return this.e8(b)},
e8(a){var s,r,q,p,o=this,n=o.d
if(n==null)return!1
s=o.bx(a)
r=n[s]
q=o.bF(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete n[s]
o.cb(p)
return!0},
c7(a,b){A.v(this).c.a(b)
if(t.O.a(a[b])!=null)return!1
a[b]=this.bN(b)
return!0},
dK(a,b){var s
if(a==null)return!1
s=t.O.a(a[b])
if(s==null)return!1
this.cb(s)
delete a[b]
return!0},
cu(){this.r=this.r+1&1073741823},
bN(a){var s,r=this,q=new A.dG(A.v(r).c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.cu()
return q},
cb(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.cu()},
bx(a){return J.H(a)&1073741823},
bF(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.M(a[r].a,b))return r
return-1},
$ijT:1}
A.dG.prototype={}
A.bj.prototype={
gq(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.i(A.I(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iF:1}
A.A.prototype={
gv(a){return new A.bc(a,a.length,A.aq(a).i("bc<A.E>"))},
M(a,b){if(!(b>=0&&b<a.length))return A.a(a,b)
return a[b]},
gC(a){return a.length===0},
gd7(a){return a.length!==0},
gm(a){var s=a.length
if(s===0)throw A.i(A.as())
if(0>=s)return A.a(a,0)
return a[0]},
gI(a){var s,r=a.length
if(r===0)throw A.i(A.as())
s=r-1
if(!(s>=0))return A.a(a,s)
return a[s]},
t(a,b){var s,r=a.length
for(s=0;s<r;++s)if(a[s]===b)return!0
return!1},
a4(a,b){var s,r,q
A.aq(a).i("k(A.E)").a(b)
s=a.length
for(r=s,q=0;q<s;++q){if(!(q<r))return A.a(a,q)
if(!b.$1(a[q]))return!1
r=a.length
if(s!==r)throw A.i(A.I(a))}return!0},
E(a,b){var s,r,q
A.aq(a).i("k(A.E)").a(b)
s=a.length
for(r=s,q=0;q<s;++q){if(!(q<r))return A.a(a,q)
if(b.$1(a[q]))return!0
r=a.length
if(s!==r)throw A.i(A.I(a))}return!1},
a_(a,b,c,d){var s,r,q,p
d.a(b)
A.aq(a).L(d).i("1(1,A.E)").a(c)
s=a.length
for(r=s,q=b,p=0;p<s;++p){if(!(p<r))return A.a(a,p)
q=c.$2(q,a[p])
r=a.length
if(s!==r)throw A.i(A.I(a))}return q},
an(a){var s,r=A.fo(A.aq(a).i("A.E"))
for(s=0;s<a.length;++s)r.j(0,a[s])
return r},
V(a,b){var s
A.aq(a).i("k(A.E)").a(b)
for(s=0;s<a.length;++s)if(b.$1(a[s]))return s
return-1},
p(a){return A.j6(a,"[","]")}}
A.N.prototype={
aQ(a,b,c){var s=A.v(this)
return A.jU(this,s.i("N.K"),s.i("N.V"),b,c)},
U(a,b){var s,r,q,p=A.v(this)
p.i("~(N.K,N.V)").a(b)
for(s=this.gad(),s=s.gv(s),p=p.i("N.V");s.n();){r=s.gq()
q=this.h(0,r)
b.$2(r,q==null?p.a(q):q)}},
gl(a){var s=this.gad()
return s.gl(s)},
gC(a){var s=this.gad()
return s.gC(s)},
p(a){return A.jb(this)},
$iS:1}
A.fq.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.w(a)
r.a=(r.a+=s)+": "
s=A.w(b)
r.a+=s},
$S:19}
A.aI.prototype={
gC(a){return this.gl(this)===0},
D(a,b){var s
for(s=J.ah(A.v(this).i("e<1>").a(b));s.n();)this.j(0,s.gq())},
eu(a){var s,r,q
for(s=A.kb(a,a.r,A.v(a).c),r=s.$ti.c;s.n();){q=s.d
if(!this.t(0,q==null?r.a(q):q))return!1}return!0},
p(a){return A.j6(this,"{","}")},
M(a,b){var s,r
A.dm(b,"index")
s=this.gv(this)
for(r=b;s.n();){if(r===0)return s.gq();--r}throw A.i(A.fh(b,b-r,this,"index"))},
$it:1,
$ie:1,
$iaU:1}
A.cz.prototype={}
A.dE.prototype={
h(a,b){var s,r=this.b
if(r==null)return this.c.h(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.e5(b):s}},
gl(a){return this.b==null?this.c.a:this.b3().length},
gC(a){return this.gl(0)===0},
gad(){if(this.b==null){var s=this.c
return new A.ab(s,A.v(s).i("ab<1>"))}return new A.dF(this)},
U(a,b){var s,r,q,p,o=this
t.fH.a(b)
if(o.b==null)return o.c.U(0,b)
s=o.b3()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.il(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.i(A.I(o))}},
b3(){var s=t.g.a(this.c)
if(s==null)s=this.c=A.b(Object.keys(this.a),t.s)
return s},
e5(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.il(this.a[a])
return this.b[a]=s}}
A.dF.prototype={
gl(a){return this.a.gl(0)},
M(a,b){var s=this.a
if(s.b==null)s=s.gad().M(0,b)
else{s=s.b3()
if(!(b>=0&&b<s.length))return A.a(s,b)
s=s[b]}return s},
gv(a){var s=this.a
if(s.b==null){s=s.gad()
s=s.gv(s)}else{s=s.b3()
s=new J.b1(s,s.length,A.j(s).i("b1<1>"))}return s}}
A.cU.prototype={}
A.cW.prototype={}
A.c3.prototype={
p(a){var s=A.cX(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.d6.prototype={
p(a){return"Cyclic error in JSON stringify"}}
A.fk.prototype={
ez(a,b){var s=A.n_(a,this.geA().a)
return s},
eB(a,b){var s=A.m9(a,this.geC().b,null)
return s},
geC(){return B.bk},
geA(){return B.bj}}
A.fm.prototype={}
A.fl.prototype={}
A.i5.prototype={
dj(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=B.e.a2(a,r,q)
r=q+1
o=A.a0(92)
s.a+=o
o=A.a0(117)
s.a+=o
o=A.a0(100)
s.a+=o
o=p>>>8&15
o=A.a0(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=A.a0(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.a0(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=B.e.a2(a,r,q)
r=q+1
o=A.a0(92)
s.a+=o
switch(p){case 8:o=A.a0(98)
s.a+=o
break
case 9:o=A.a0(116)
s.a+=o
break
case 10:o=A.a0(110)
s.a+=o
break
case 12:o=A.a0(102)
s.a+=o
break
case 13:o=A.a0(114)
s.a+=o
break
default:o=A.a0(117)
s.a+=o
o=A.a0(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=A.a0(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.a0(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=B.e.a2(a,r,q)
r=q+1
o=A.a0(92)
s.a+=o
o=A.a0(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=B.e.a2(a,r,m)},
bv(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.i(new A.d6(a,null))}B.a.j(s,a)},
bn(a){var s,r,q,p,o=this
if(o.di(a))return
o.bv(a)
try{s=o.b.$1(a)
if(!o.di(s)){q=A.jR(a,null,o.gcA())
throw A.i(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.j_(p)
q=A.jR(a,r,o.gcA())
throw A.i(q)}},
di(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=B.m.p(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.dj(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.bv(a)
q.f_(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return!0}else if(t.f.b(a)){q.bv(a)
r=q.f0(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
f_(a){var s,r=this.c
r.a+="["
if(J.jC(a)){if(0>=a.length)return A.a(a,0)
this.bn(a[0])
for(s=1;s<a.length;++s){r.a+=","
this.bn(a[s])}}r.a+="]"},
f0(a){var s,r,q,p,o,n,m=this,l={}
if(a.gC(a)){m.c.a+="{}"
return!0}s=a.gl(a)*2
r=A.am(s,null,!1,t.Q)
q=l.a=0
l.b=!0
a.U(0,new A.i6(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.dj(A.u(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.bn(r[n])}p.a+="}"
return!0}}
A.i6.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.a.k(s,r.a++,a)
B.a.k(s,r.a++,b)},
$S:19}
A.i4.prototype={
gcA(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.b4.prototype={
a1(a,b){if(b==null)return!1
return b instanceof A.b4&&this.a===b.a},
gK(a){return B.d.gK(this.a)},
H(a,b){return B.d.H(this.a,t.fu.a(b).a)},
p(a){var s,r,q,p=this.a,o=p%36e8,n=B.d.b7(o,6e7)
o%=6e7
s=n<10?"0":""
r=B.d.b7(o,1e6)
q=r<10?"0":""
return""+(p/36e8|0)+":"+s+n+":"+q+r+"."+B.e.eO(B.d.p(o%1e6),6,"0")},
$ial:1}
A.dz.prototype={
p(a){return this.a3()},
$iai:1}
A.E.prototype={}
A.cN.prototype={
p(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.cX(s)
return"Assertion failed"}}
A.cq.prototype={}
A.az.prototype={
gbC(){return"Invalid argument"+(!this.a?"(s)":"")},
gbB(){return""},
p(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.w(p),n=s.gbC()+q+o
if(!s.a)return n
return n+s.gbB()+": "+A.cX(s.gbX())},
gbX(){return this.b}}
A.bB.prototype={
gbX(){return A.kr(this.b)},
gbC(){return"RangeError"},
gbB(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.w(q):""
else if(q==null)s=": Not greater than or equal to "+A.w(r)
else if(q>r)s=": Not in inclusive range "+A.w(r)+".."+A.w(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.w(r)
return s}}
A.cY.prototype={
gbX(){return A.d(this.b)},
gbC(){return"RangeError"},
gbB(){if(A.d(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gl(a){return this.f}}
A.cr.prototype={
p(a){return"Unsupported operation: "+this.a}}
A.dv.prototype={
p(a){return"UnimplementedError: "+this.a}}
A.bC.prototype={
p(a){return"Bad state: "+this.a}}
A.cV.prototype={
p(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.cX(s)+"."}}
A.dh.prototype={
p(a){return"Out of Memory"},
$iE:1}
A.ck.prototype={
p(a){return"Stack Overflow"},
$iE:1}
A.i2.prototype={
p(a){return"Exception: "+this.a}}
A.er.prototype={
p(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=B.e.a2(q,0,75)+"..."
return r+"\n"+q}else return r}}
A.e.prototype={
a6(a,b){var s,r
A.v(this).i("e.E(e.E,e.E)").a(b)
s=this.gv(this)
if(!s.n())throw A.i(A.as())
r=s.gq()
while(s.n())r=b.$2(r,s.gq())
return r},
a_(a,b,c,d){var s,r
d.a(b)
A.v(this).L(d).i("1(1,e.E)").a(c)
for(s=this.gv(this),r=b;s.n();)r=c.$2(r,s.gq())
return r},
a4(a,b){var s
A.v(this).i("k(e.E)").a(b)
for(s=this.gv(this);s.n();)if(!b.$1(s.gq()))return!1
return!0},
au(a,b){var s,r,q=this.gv(this)
if(!q.n())return""
s=J.b0(q.gq())
if(!q.n())return s
if(b.length===0){r=s
do r+=J.b0(q.gq())
while(q.n())}else{r=s
do r=r+b+J.b0(q.gq())
while(q.n())}return r.charCodeAt(0)==0?r:r},
E(a,b){var s
A.v(this).i("k(e.E)").a(b)
for(s=this.gv(this);s.n();)if(b.$1(s.gq()))return!0
return!1},
gl(a){var s,r=this.gv(this)
for(s=0;r.n();)++s
return s},
gC(a){return!this.gv(this).n()},
eU(a,b){var s=A.v(this)
return new A.co(this,s.i("k(e.E)").a(b),s.i("co<e.E>"))},
gm(a){var s=this.gv(this)
if(!s.n())throw A.i(A.as())
return s.gq()},
M(a,b){var s,r
A.dm(b,"index")
s=this.gv(this)
for(r=b;s.n();){if(r===0)return s.gq();--r}throw A.i(A.fh(b,b-r,this,"index"))},
p(a){return A.lD(this,"(",")")}}
A.aR.prototype={
p(a){return"MapEntry("+A.w(this.a)+": "+A.w(this.b)+")"}}
A.an.prototype={
gK(a){return A.D.prototype.gK.call(this,0)},
p(a){return"null"}}
A.D.prototype={$iD:1,
a1(a,b){return this===b},
gK(a){return A.cg(this)},
p(a){return"Instance of '"+A.dk(this)+"'"},
gP(a){return A.nn(this)},
toString(){return this.p(this)}}
A.bD.prototype={
gl(a){return this.a.length},
p(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$ilZ:1}
A.dC.prototype={
A(a){if(a<=0||a>4294967296)throw A.i(A.k0(u.c+a))
return Math.random()*a>>>0},
$ijd:1}
A.dD.prototype={
dC(){var s=self.crypto
if(s!=null)if(s.getRandomValues!=null)return
throw A.i(A.bG("No source of cryptographically secure random numbers available."))},
aD(){var s,r,q=this.a
crypto.getRandomValues(J.jA(B.ax.gd0(q),1,7))
q.$flags&2&&A.W(q,9)
q.setUint8(0,63)
s=q.getUint8(1)
q.setUint8(1,(s|240)>>>0)
r=q.getFloat64(0,!1)-1
return(s&16)!==0?r+11102230246251565e-32:r},
A(a){var s,r,q,p,o,n,m,l
if(a<=0||a>4294967296)throw A.i(A.k0(u.c+a))
if(a>255)if(a>65535)s=a>16777215?4:3
else s=2
else s=1
r=this.a
r.$flags&2&&A.W(r,11)
r.setUint32(0,0,!1)
q=4-s
p=A.d(Math.pow(256,s))
for(o=a-1,n=(a&o)>>>0===0;;){crypto.getRandomValues(J.jA(B.ax.gd0(r),q,s))
m=r.getUint32(0,!1)
if(n)return(m&o)>>>0
l=m%a
if(m-l+a<p)return l}},
$ijd:1}
A.dI.prototype={
cZ(a){var s,r,q,p
if(this.a.id){s=this.f
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a]
p=this.d
if(!(p>=0&&p<r))return A.a(s,p)
p=q===s[p]
s=p}else s=!1
return s},
dd(a,b){var s,r,q,p=this.e,o=p.length
for(s=this.d,r=a,q=0;q<o;++q){r=B.d.B(r+b+o,o)
if(p[r]>=0&&r!==s)return r}return a},
gbg(){var s,r,q,p=A.b([],t.t)
for(s=this.e,r=this.d,q=0;q<s.length;++q)if(q!==r&&s[q]>=0)p.push(q)
return p},
gd9(){var s=this.gbg(),r=A.j(s),q=r.i("n<1>"),p=A.o(new A.n(s,r.i("k(1)").a(new A.i8(this)),q),q.i("e.E")),o=p.length===0?s:p
return B.a.a6(o,new A.i9(this))}}
A.i8.prototype={
$1(a){return!this.a.cZ(A.d(a))},
$S:3}
A.i9.prototype={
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
A.ae.prototype={}
A.cQ.prototype={
gaV(){switch(this.a.a){case 0:var s=20
break
case 1:s=6
break
case 2:s=1
break
case 3:s=0.5
break
default:s=null}return s},
X(a,b,c,d){var s=this.b.A(100),r=[a,b,c,d],q=this.a.a
if(!(q<r.length))return A.a(r,q)
return s<r[q]},
eV(a){var s=a.b,r=s.d*1000
if(s.a.c!==B.f)return Math.min(A.mC(a,this.b),B.m.aR(r*0.5))
return Math.min(650+this.b.A(900)+Math.min(a.gal().length,10)*55,B.m.aR(r*0.5))},
ew(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=a.b,b=c.a.c
if(b!==B.f)return A.lm(d,a)
if(a.gdc())return A.q(["a","give","c",d.dU(a.d).gF()],t.N,t.z)
if(a.ay===B.L){s=a.ch
s=s==null?null:s.c
s=s===a.a}else s=!1
if(s)return d.e7(a)
if(!a.gav())return null
r=A.l8(a)
s=c.ch!==B.X
if(!s||r.length===0)q=0
else{p=A.j(r)
q=new A.n(r,p.i("k(1)").a(new A.ed(a)),p.i("n<1>")).gl(0)/r.length}p=a.gbi()
o=a.d
n=t.t
m=A.b([],n)
for(l=a.c,k=l.length,j=0;j<l.length;l.length===k||(0,A.f)(l),++j){i=l[j]
m.push(i.d===0&&i.e===0?i.c:-1)}n=A.b([],n)
for(k=l.length,j=0;j<l.length;l.length===k||(0,A.f)(l),++j)n.push(l[j].b)
if(b===B.v)b=a.gav()&&!a.at
else{b=!1
if(a.gav())if(!a.at)if(s)if(a.e>0||a.f.length!==0)b=c.CW||a.gal().length===0}h=d.cz(new A.dI(c,p,o,a.a,m,n,a.y,b,a.gd1(),q),a.gal())
g=B.a.gm(h)
b=d.a
if(b.a>=2&&h.length>1){f=b===B.ad
b=f?6:3
b=A.bE(h,0,A.aY(b,"count",t.S),A.j(h).c).bj(0)
g=d.dY(a,b,r,f?14:3)}e=A.q(["tn",a.cy],t.N,t.z)
b=g.a
if(J.aN(b)){e.k(0,"a",g.d?"draw":"pass")
return e}e.k(0,"a","play")
e.k(0,"c",A.P(b))
s=g.b
if(s>=0)e.k(0,"g",s)
if(c.dx&&o.length-b.length===1&&d.X(55,85,96,100))e.k(0,"call",!0)
return e},
dU(a){var s,r,q,p,o,n
t.v.a(a)
if(this.a===B.A){s=this.b.A(a.length)
if(!(s>=0&&s<a.length))return A.a(a,s)
return a[s]}s=t.S
r=A.z(s,s)
for(s=a.length,q=0;q<a.length;a.length===s||(0,A.f)(a),++q){p=a[q]
if(p.d==null){o=p.c
n=r.h(0,o)
r.k(0,o,(n==null?0:n)+1)}}return B.a.a6(a,new A.e_(new A.e0(r)))},
e7(a){var s,r,q,p=a.ch
p.toString
s=a.d
r=B.a.E(s,new A.e4())
if(a.b.cx&&a.fx===0&&p.a===B.j&&B.a.E(s,new A.e5())&&this.X(35,60,90,95))return A.q(["a","react","k","stack"],t.N,t.z)
if(r){q=B.a.E(a.c,new A.e6())
if(p.a===B.j||s.length<=4||q?this.X(65,92,100,100):this.X(50,70,55,50))return A.q(["a","react","k","shield"],t.N,t.z)}return A.q(["a","react","k","accept"],t.N,t.z)},
cz(a,b){var s,r,q,p,o,n,m,l,k,j=this
t.B.a(b)
s=A.b([],t.dA)
r=A.C(t.N)
for(q=b.length,p=0;p<b.length;b.length===q||(0,A.f)(b),++p){o=b[p]
n=B.a.gm(o).d
if(n!=null&&!r.j(0,n.c))continue
B.a.j(s,j.ef(a,o))}if(a.w){q=a.e
n=a.gd9()
if(!(n>=0&&n<q.length))return A.a(q,n)
m=q[n]<=2?5:0
l=j.a===B.A?3:-6
q=a.y
q=new A.ae(B.b,-1,q*10-(1-q)*8+m+l)
q.d=!0
B.a.j(s,q)}if(a.x){q=j.a.a
if(!(q<4))return A.a(B.an,q)
B.a.j(s,new A.ae(B.b,-1,B.an[q]))}for(q=s.length,n=j.b,p=0;p<s.length;s.length===q||(0,A.f)(s),++p){k=s[p]
k.c=k.c+(n.aD()-0.5)*2*j.gaV()}B.a.R(s,new A.e2())
return s},
ef(a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
t.v.a(a4)
s=J.ay(a4)
r=a3.c
q=r.length-a4.length
p=this.a.a>=2
o=a3.d
n=a3.r
m=a3.dd(o,n)
l=a3.e
if(!(m>=0&&m<l.length))return A.a(l,m)
k=l[m]
j=a3.gd9()
if(!(j>=0&&j<l.length))return A.a(l,j)
i=l[j]
h=!a3.cZ(m)
g=s.d
if(g==null){o=a4.length
n=a3.b
f=n.a8(s.c)
n=J.aN(n.b)?0.75:0.45
e=10*o-f*n
n=A.j(r)
o=n.i("k(1)")
n=n.i("n<1>")
d=new A.n(r,o.a(new A.e7(s)),n).gl(0)
l=a4.length
if(d>l){g=p?3:2
e-=g*(d-l)}if(p&&a3.a.z&&l===1)if(new A.n(r,o.a(new A.e8(s)),n).gl(0)===1)e-=1.5
if(p&&i<=3)e+=f*0.7
return new A.ae(a4,-1,q===0?e+1000:e)}r=a3.b
c=r.b
b=J.a8(c)
a=!b.gC(c)&&c.length===1&&r.a8(b.gI(c).c)>=9
a0=-1
switch(g.a){case 0:if(h)if(k<=2)r=15
else r=k<=4?8:4
else r=-12
e=1+r
break
case 3:if(h)r=k<=2?12:3
else r=-10
e=1+r
if(a3.gbg().length===1)e+=4
break
case 2:a1=a3.dd(o,-n)
if(a3.gbg().length===1)e=8
else{if(!(a1>=0&&a1<l.length))return A.a(l,a1)
if(k<l[a1])e=3+(k<=2?9:3)
else e=3}break
case 4:e=1+(a?6:1)
if(q<=4)e+=4
if(q===0)e+=2
break
case 5:e=1-(p?6:2)
if(q<=1)e+=6
break
case 1:e=1+((q-i)*4.5-4)
if(q===0)e-=1500
a0=j
break
case 6:r=a3.gbg()
o=A.j(r)
n=o.i("y<1,c>")
a2=A.o(new A.y(r,o.i("c(1)").a(new A.e9(a3)),n),n.i("K.E"))
e=1+((q-B.a.a6(a2,new A.ea())/a2.length)*4-3)
if(i<=1)e+=10
if(q===0)e-=1300
break
case 7:e=1+(10+(i<=2?8:0))
if(q<=1)e+=10
a0=j
break
default:e=1}if(p&&q<=3&&q>0&&g!==B.T)e+=4
if(b.gC(c)&&q>3)e-=3
return new A.ae(a4,a0,q===0?e+1000:e)},
dY(a2,a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
t.aJ.a(a3)
t.v.a(a4)
if(B.a.gm(a3).c>500)return B.a.gm(a3)
s=a3.length
r=A.am(s,0,!1,t.i)
q=this.b
p=new A.cQ(B.ac,q)
for(o=a2.a,n=t.z,m=a2.c,l=t.U,k=0;k<a5;++k){j=A.o(a4,l)
B.a.a7(j,q)
for(i=0;i<a3.length;++i){h=A.o(j,l)
g=this.dX(a2,h)
f=A.j3(g,q)
if(!(i<a3.length))return A.a(a3,i)
e=a3[i]
if(!(o>=0&&o<m.length))return A.a(m,o)
h=m[o]
d=e.a
if(J.aN(d))d=A.q(["a",e.d?"draw":"pass"],n,n)
else d=A.q(["a","play","c",A.P(d),"g",e.b,"call",!0],n,n)
f.aO(h.a,d,0)
c=a2.gN().gl(0)*3
h=g.b
b=0
for(;;){if(b<c){d=g.Q
d=d!==B.E&&d!==B.C}else d=!1
if(!d)break
if(!(o<h.length))return A.a(h,o)
d=h[o]
if(!(d.d===0&&d.e===0))break
p.e6(f);++b}if(!(i<s))return A.a(r,i)
B.a.k(r,i,r[i]+A.l7(g,o))}}a=new A.e1(r,a5,a3)
for(a0=0,a1=1;s=a3.length,a1<s;++a1){s=a.$1(a1)
q=a.$1(a0)
if(typeof s!=="number")return s.bo()
if(typeof q!=="number")return A.bn(q)
if(s>q)a0=a1}if(!(a0>=0&&a0<s))return A.a(a3,a0)
return a3[a0]},
dX(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
t.v.a(b)
s=a.b.ev(0)
r=A.b([],t.c)
for(q=a.c,p=q.length,o=t.Y,n=t.N,m=t.S,l=0;l<q.length;q.length===p||(0,A.f)(q),++l){k=q[l]
j=new A.aH(k.a,k.b,A.b([],o),A.z(n,m))
j.d=k.d
j.e=k.e
r.push(j)}i=A.j4(s,r)
for(s=i.b,r=a.a,p=a.d,n=t.U,h=0;h<q.length;++h){j=s.length
if(h===r){if(!(h<j))return A.a(s,h)
j=s[h]
g=A.o(p,n)
j.sak(g)}else{f=Math.min(q[h].c,b.length)
if(!(h<j))return A.a(s,h)
j=s[h]
g=A.b([],o)
for(e=0;e<f;++e){if(0>=b.length)return A.a(b,-1)
g.push(b.pop())}j.sak(g)}}i.saj(b)
s=A.o(a.f,n)
i.saq(s)
s=A.b([],t.u)
for(r=a.r,q=r.length,l=0;l<r.length;r.length===q||(0,A.f)(r),++l){p=A.o(r[l],n)
s.push(p)}i.saw(s)
i.r=a.x
i.w=a.y
i.x=a.z
i.sag(A.fp(a.Q,m))
i.sar(A.fp(a.as,m))
i.ax=a.cx
s=i.ay=a.cy
i.cy=s+a.fr
i.db=s+a.fx
i.dy=a.go
s=A.o(a.id,m)
i.sbh(s)
i.CW=1099511627776
i.cx=2199023255552
return i},
e6(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=a.a
if(f.Q===B.L){s=f.b
r=f.as.c
if(!(r>=0&&r<s.length))return A.a(s,r)
q=s[r]
s=B.a.E(q.c,new A.e3())?"shield":"accept"
r=t.z
a.aO(q.a,A.q(["a","react","k",s],r,r),0)
a.c0()
return}s=f.b
r=f.r
if(!(r>=0&&r<s.length))return A.a(s,r)
p=s[r]
o=f.a0()
n=A.bp(o,p.c)
r=p.c
m=f.r
l=t.t
k=A.b([],l)
for(j=s.length,i=0;i<s.length;s.length===j||(0,A.f)(s),++i){h=s[i]
k.push(h.d===0&&h.e===0?h.c.length:-1)}l=A.b([],l)
for(j=s.length,i=0;i<s.length;s.length===j||(0,A.f)(s),++i)l.push(s[i].b)
s=f.w
j=f.e.length!==0||n.length===0
g=B.a.gm(this.cz(new A.dI(f.a,o,r,m,k,l,s,!1,j,0),n))
s=g.a
r=t.z
s=J.aN(s)?A.q(["a","pass"],r,r):A.q(["a","play","c",A.P(s),"g",g.b,"call",!0],r,r)
a.aO(p.a,s,0)
a.c0()}}
A.ed.prototype={
$1(a){var s
t.U.a(a)
s=this.a.gbi()
return A.bQ(new A.cm(s.a,s.b,s.c,s.d,null,-1,0),A.b([a],t.Y))==null},
$S:0}
A.eb.prototype={
$1(a){return t.U.a(a).a},
$S:1}
A.ec.prototype={
$1(a){return!this.a.t(0,t.U.a(a).a)},
$S:0}
A.e0.prototype={
$1(a){var s,r
if(a.d!=null)s=20
else{s=a.c
r=this.a.h(0,s)
r.toString
r=s+(r-1)*4
s=r}return s},
$S:38}
A.e_.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.dk()
if(typeof r!=="number")return A.bn(r)
return s<r?b:a},
$S:8}
A.e4.prototype={
$1(a){return t.U.a(a).d===B.H},
$S:0}
A.e5.prototype={
$1(a){return t.U.a(a).d===B.j},
$S:0}
A.e6.prototype={
$1(a){t.bI.a(a)
return a.d===0&&a.e===0&&a.c<=3},
$S:37}
A.e2.prototype={
$2(a,b){var s=t.g2
s.a(a)
return B.m.H(s.a(b).c,a.c)},
$S:36}
A.e7.prototype={
$1(a){t.U.a(a)
return a.d==null&&a.c===this.a.c},
$S:0}
A.e8.prototype={
$1(a){return t.U.a(a).b==this.a.b},
$S:0}
A.e9.prototype={
$1(a){var s
A.d(a)
s=this.a.e
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a]},
$S:2}
A.ea.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.e1.prototype={
$1(a){var s,r=this.a
if(!(a<r.length))return A.a(r,a)
r=r[a]
s=this.c
if(!(a<s.length))return A.a(s,a)
return r/this.b+s[a].c*0.12},
$S:22}
A.dZ.prototype={
$1(a){return t.U.a(a).d!=null},
$S:0}
A.e3.prototype={
$1(a){return t.U.a(a).d===B.H},
$S:0}
A.eF.prototype={
$1(a){var s,r,q,p,o,n
t.v.a(a)
s=A.b([],t.Y)
for(r=this.a,q=r.length,p=J.a8(a),o=0;o<r.length;r.length===q||(0,A.f)(r),++o){n=r[o]
if(!p.t(a,n))s.push(n)}return s},
$S:23}
A.eC.prototype={
$1(a){var s,r,q,p,o,n,m,l
t.v.a(a)
s=A.am(4,0,!1,t.S)
for(r=a.length,q=this.a,p=0;p<a.length;a.length===r||(0,A.f)(a),++p){o=a[p]
if(A.eG(q,o)>=0){n=A.eG(q,o)
if(!(n>=0&&n<4))return A.a(s,n)
B.a.k(s,n,s[n]+1)}}m=q.b.A(4)
r=q.a!==B.A
l=0
for(;;){if(!(l<4&&r))break
if(!(l<4))return A.a(s,l)
q=s[l]
if(!(m>=0&&m<4))return A.a(s,m)
if(q>s[m])m=l;++l}return m},
$S:34}
A.eD.prototype={
$1(a){t.U.a(a)
return a.e!=null&&a.b==null},
$S:0}
A.eE.prototype={
$1(a){var s=this.a
return A.eG(s,t.U.a(a))===A.eG(s,this.b)},
$S:0}
A.es.prototype={
$1(a){t.L.a(a)
if(0>=a.length)return A.a(a,0)
return a[0]===this.a.a},
$S:12}
A.ev.prototype={
$1(a){var s=this.a.d,r=A.j(s)
return new A.n(s,r.i("k(1)").a(new A.ew(a)),r.i("n<1>")).gl(0)},
$S:1}
A.ew.prototype={
$1(a){return t.U.a(a).c===this.a.c},
$S:0}
A.eu.prototype={
$1(a){var s,r=a.c
if(r===2)r=15
s=this.a.$1(a)
if(typeof s!=="number")return s.bp()
return r+(s-1)*3},
$S:1}
A.et.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return J.ax(s.$1(a),s.$1(b))},
$S:5}
A.eJ.prototype={
$1(a){var s=this.a.d,r=A.j(s)
return new A.n(s,r.i("k(1)").a(new A.eK(a)),r.i("n<1>")).gl(0)},
$S:2}
A.eK.prototype={
$1(a){return t.U.a(a).c===this.a},
$S:0}
A.eH.prototype={
$1(a){return!J.jB(this.a,t.U.a(a))},
$S:0}
A.eI.prototype={
$1(a){return t.U.a(a).c===2},
$S:0}
A.ey.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=B.d.H(s.h(0,b).length,s.h(0,a).length)
return r!==0?r:B.d.H(a,b)},
$S:4}
A.ez.prototype={
$1(a){return!B.a.t(this.a,t.U.a(a))},
$S:0}
A.eA.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.eB.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return B.d.H(s.h(0,a.c).length,s.h(0,b.c).length)},
$S:5}
A.ex.prototype={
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
else k=B.d.B((f===2?n:q)*14+l-1,56)
if(k<0)continue
j=B.d.B(a-k+56,56)
if(j>=1&&j<=6&&l+j<=56)++r}}++q}return r},
$S:2}
A.fZ.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.dk()
if(typeof r!=="number")return A.bn(r)
return s<r?b:a},
$S:8}
A.fY.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=this.a
s=r.$1(b)
r=r.$1(a)
if(typeof s!=="number")return s.bo()
if(typeof r!=="number")return A.bn(r)
return s>r?b:a},
$S:8}
A.fy.prototype={
$1(a){return J.ay(t.v.a(a))},
$S:24}
A.fE.prototype={
$1(a){var s=this.a
return A.jn(a,s)*10+A.dL(a,s)},
$S:1}
A.fz.prototype={
$1(a){t.U.a(a)
return a.c===14&&a.f.a!==this.a},
$S:0}
A.fA.prototype={
$1(a){return t.U.a(a).f.a!==this.a},
$S:0}
A.fB.prototype={
$1(a){return t.U.a(a).f.a!==this.a},
$S:0}
A.fC.prototype={
$1(a){var s=this.a
return A.jn(a,s)*10-A.dL(a,s)},
$S:1}
A.fD.prototype={
$1(a){var s=this.a,r=A.dL(a,s)
return r+(a.f.a===s?200:0)},
$S:1}
A.fx.prototype={
$1(a){var s,r,q,p,o=A.o(this.a.d,t.U),n=this.b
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
break}s+=p}else if(q.c===14)++s}return s+A.jL(this.c)*0.15},
$S:22}
A.h3.prototype={
$1(a){return A.jc(this.a,a)},
$S:1}
A.fF.prototype={
$2(a,b){var s,r=t.U
r.a(a)
s=this.a
return B.d.H(A.jc(s,r.a(b)),A.jc(s,a))},
$S:5}
A.fG.prototype={
$1(a){return J.ay(t.v.a(a))},
$S:24}
A.fH.prototype={
$1(a){t.U.a(a)
return!(a.f===B.G&&a.c>=12)},
$S:0}
A.fJ.prototype={
$1(a){return t.U.a(a).f==this.a},
$S:0}
A.fK.prototype={
$1(a){return t.U.a(a).c},
$S:1}
A.fI.prototype={
$1(a){return t.U.a(a).c<this.a},
$S:0}
A.fL.prototype={
$1(a){return a.c},
$S:1}
A.fM.prototype={
$1(a){return A.dM(t.U.a(a))===0},
$S:0}
A.fN.prototype={
$1(a){t.U.a(a)
return!(a.f===B.G&&a.c===12)},
$S:0}
A.fO.prototype={
$1(a){return a.c},
$S:1}
A.fP.prototype={
$1(a){return a.c},
$S:1}
A.h_.prototype={
$1(a){return J.jB(t.v.a(a),this.a)},
$S:7}
A.h0.prototype={
$2(a,b){var s
A.d(a)
t.v.a(b)
s=A.bP(b)
return a+A.iU(s==null?b:s)},
$S:25}
A.h1.prototype={
$1(a){var s
t.U.a(a)
if(a.a!==this.a)s=!(a.f!=null&&a.c===0)
else s=!1
return s},
$S:0}
A.h2.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j
for(s=this.a,r=s.length,q=a.f,p=a.c,o=a.a,n=0,m=0;m<r;++m){l=s[m]
if(l.a!==o)k=l.f!=null&&l.c===0
else k=!0
if(k)continue
k=l.c
if(k===p&&l.f!=q)n+=6
j=l.f==q
if(j&&Math.abs(k-p)===1)n+=6
if(j&&Math.abs(k-p)===2)n+=3}s=q!=null&&p===0?25:A.dO(p)
return n*10-s+B.m.aR(A.jL(this.b)*4)},
$S:1}
A.fQ.prototype={
$1(a){t.U.a(a)
return!(a.f!=null&&a.c===0)},
$S:0}
A.fR.prototype={
$0(){return this.a},
$S:26}
A.fS.prototype={
$0(){return this.a},
$S:26}
A.fT.prototype={
$1(a){return A.bP(t.v.a(a))==null},
$S:7}
A.fU.prototype={
$2(a,b){var s,r=t.v
r.a(a)
r=A.bP(r.a(b))
r.toString
r=A.iU(r)
s=A.bP(a)
s.toString
return B.d.H(r,A.iU(s))},
$S:27}
A.fV.prototype={
$1(a){return this.a.t(0,t.U.a(a).a)},
$S:0}
A.fW.prototype={
$1(a){return t.U.a(a).a},
$S:1}
A.a6.prototype={
a3(){return"Suit."+this.b}}
A.Y.prototype={
a3(){return"Power."+this.b}}
A.aV.prototype={
a3(){return"Special."+this.b}}
A.ad.prototype={
a3(){return"Pip."+this.b}}
A.l.prototype={
gbm(){var s=this,r=s.e!=null
if(r&&s.b==null)r=50
else if(r)r=20
else r=s.d!=null?15:s.c
return r},
gF(){var s,r,q=this,p=q.d
if(p!=null)return p.c+"."+q.a
p=q.f
if(p!=null)return p.c+q.c+"."+q.a
p=q.e
if(p!=null){s=q.b
s=s==null?null:s.c
if(s==null)s="n"
p=p.c
r=q.c
return s+p+A.w(r===0?"":r)+"."+q.a}return q.b.c+q.c+"."+q.a},
a1(a,b){var s=this
if(b==null)return!1
return b instanceof A.l&&b.a===s.a&&b.b==s.b&&b.c===s.c&&b.d==s.d&&b.e==s.e&&b.f==s.f},
gK(a){var s=this
return A.h5(s.a,s.b,s.c,s.d,s.e,s.f)},
p(a){return this.gF()}}
A.eL.prototype={
$1(a){var s
t._.a(a)
s=this.a
if(0>=s.length)return A.a(s,0)
return a.c===s[0]},
$S:28}
A.G.prototype={
a3(){return"GameMode."+this.b}}
A.a4.prototype={
a3(){return"Game."+this.b}}
A.R.prototype={
a3(){return"HouseRule."+this.b}}
A.aO.prototype={
a3(){return"DrawRule."+this.b}}
A.aA.prototype={
a3(){return"BotLevel."+this.b}}
A.a_.prototype={
a3(){return"ChaosEvent."+this.b}}
A.hA.prototype={
gc_(){var s,r=this.a.c
A:{s=4
if(B.r===r||B.w===r||B.q===r){s=3
break A}if(B.u===r)break A
if(!this.id)s=this.go?3:2
break A}return s},
geM(){var s,r=this.a.c
A:{if(B.x===r){s=2
break A}if(B.p===r||B.t===r||B.u===r||B.q===r){s=4
break A}if(B.v===r){s=6
break A}s=8
break A}return s},
gey(){return this.a.c===B.o&&this.b>4?2:1},
gex(){var s,r=this,q=r.a.c
A:{if(B.l===q){s=113
break A}if(B.t===q||B.x===q){s=0
break A}if(B.u===q){s=32
break A}if(B.q===q){s=r.b===3?51:52
break A}if(B.v===q){s=108
break A}if(B.f===q){s=r.gdI()
break A}s=52*r.gey()
break A}return s},
gdI(){var s=this,r=s.y
return s.r*s.w.length*s.x.length+new A.ac(r,A.v(r).i("ac<2>")).a_(0,0,new A.hF(),t.S)},
c1(){var s,r,q=this,p="turnSeconds",o="maxRoundSeconds",n="handSize",m="lastCardPenalty",l="lastCardWindow",k=A.b([],t.s),j=q.b
if(j<2||j>8)B.a.j(k,"seats")
s=q.a
r=s.c
if(r!==B.f){if(j<q.gc_()||j>q.geM())B.a.j(k,"seats")
j=q.d
if(j<5||j>120)B.a.j(k,p)
j=q.f
if(j<1||j>15)B.a.j(k,"rounds")
j=q.k3
if(j<120||j>3600)B.a.j(k,o)
if(r===B.t){j=q.c
j=j<1||j>4}else{j=q.c
j=j<3||j>10}if(j)B.a.j(k,n)
j=q.dy
if(j<1||j>5)B.a.j(k,m)
j=q.fr
if(j<1000||j>1e4)B.a.j(k,l)
if(q.id||q.go)B.a.j(k,"flags")
if(!B.bz.h(0,r).eu(q.p2))B.a.j(k,"house")
return k}if(s===B.Y&&j!==2)B.a.j(k,"duelSeats")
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
if(r.length===0||A.at(r,A.j(r).c).a!==r.length)B.a.j(k,"suits")
r=q.x
if(r.length<4||A.at(r,A.j(r).c).a!==r.length||B.a.E(r,new A.hL()))B.a.j(k,"values")
r=q.y
if(new A.ac(r,A.v(r).i("ac<2>")).E(0,new A.hM()))B.a.j(k,"powers")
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
if(j*s+j>q.gex())B.a.j(k,"deckTooSmall")
return k},
d3(a,b){var s=this,r=b==null?s.b:b,q=a==null?s.k2:a
return A.k5(s.k4,s.cy,s.ok,s.r,s.CW,s.ch,q,s.k1,s.c,s.fx,s.fy,s.p2,s.dy,s.dx,s.fr,s.z,s.as,s.Q,s.at,s.k3,s.a,s.ay,s.y,s.ax,s.e,s.f,r,s.p1,s.cx,s.db,s.w,s.go,s.id,s.d,s.x)},
ev(a){return this.d3(a,null)},
d2(a){return this.d3(null,a)},
W(){var s,r,q=this,p=A.z(t.N,t.z)
p.k(0,"mode",q.a.b)
p.k(0,"seats",q.b)
p.k(0,"hand",q.c)
p.k(0,"turn",q.d)
p.k(0,"react",q.e)
p.k(0,"rounds",q.f)
p.k(0,"copies",q.r)
s=q.w
r=A.j(s)
p.k(0,"suits",new A.y(s,r.i("m(1)").a(new A.hG()),r.i("y<1,m>")).d8(0))
p.k(0,"values",B.a.au(q.x,","))
p.k(0,"powers",new A.y(B.K,t.gz.a(new A.hH(q)),t.d_).au(0,","))
p.k(0,"flags",new A.y(A.b([q.z,q.Q,q.as,q.ax,q.ay,q.CW,q.cx,q.dx,q.fx,q.fy,q.go,q.id,q.k4,q.p1],t.f7),t.g9.a(new A.hI()),t.eJ).d8(0))
p.k(0,"combo",q.at)
p.k(0,"draw",q.ch.b)
p.k(0,"atk",q.cy)
p.k(0,"steal",q.db)
p.k(0,"pen",q.dy)
p.k(0,"win",q.fr)
r=q.k1
s=A.v(r)
p.k(0,"events",new A.b5(r,s.i("m(1)").a(new A.hJ()),s.i("b5<1,m>")).au(0,","))
p.k(0,"evp",q.k2)
p.k(0,"max",q.k3)
p.k(0,"bot",q.ok.b)
s=q.p2
if(s.a!==0){r=A.v(s)
p.k(0,"house",new A.b5(s,r.i("m(1)").a(new A.hK()),r.i("b5<1,m>")).au(0,","))}return p}}
A.hF.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.hL.prototype={
$1(a){A.d(a)
return a<1||a>12},
$S:3}
A.hM.prototype={
$1(a){A.d(a)
return a<0||a>8},
$S:3}
A.hG.prototype={
$1(a){return t._.a(a).c},
$S:53}
A.hH.prototype={
$1(a){var s=this.a.y.h(0,t.a.a(a))
return s==null?0:s},
$S:30}
A.hI.prototype={
$1(a){return A.U(a)?"1":"0"},
$S:31}
A.hJ.prototype={
$1(a){return t.h.a(a).b},
$S:32}
A.hK.prototype={
$1(a){return t.V.a(a).b},
$S:33}
A.hB.prototype={
$1(a){return A.u(a)==="1"},
$S:11}
A.hC.prototype={
$1(a){return t._.a(a).c===this.a},
$S:28}
A.hD.prototype={
$1(a){return A.u(a).length!==0},
$S:11}
A.hE.prototype={
$1(a){return A.u(a).length!==0},
$S:11}
A.X.prototype={
c0(){var s=this.c,r=A.o(s,t.fp)
B.a.aC(s)
return r},
c4(a){var s,r,q,p,o,n,m,l=this.a,k=t.S,j=A.o(l.fx,k);++l.ax
s=l.a
r=A.iw(s)
B.a.a7(r,this.b)
l.saj(r)
r=t.Y
l.saq(A.b([],r))
q=t.u
l.saw(A.b([],q))
l.f=null
l.w=1
l.x=-1
l.sag(A.C(k))
l.sar(A.C(k))
l.as=null
p=t.p
l.sbV(A.b([],p))
l.dx=l.db=l.cy=0
l.dy=!1
l.fr=0
o=t.t
l.sbh(A.b([],o))
l.sd5(A.b([],o))
l.go=-1
l.k2=l.k1=l.id=0
l.sd4(A.b([],o))
l.sb_(A.b([],q))
l.saZ(A.C(k))
l.sb0(A.C(k))
l.sbe(A.b([],p))
l.p3=0
l.saE(A.b([],o))
l.sbc(A.b([],o))
l.sd6(A.z(t.N,k))
l.cx=a+s.k3*1000
for(k=l.b,s=k.length,n=0;n<k.length;k.length===s||(0,A.f)(k),++n){m=k[n]
m.sak(A.b([],r))
m.d=0
m.x=!1
m.z=m.y=0}this.a9(j,a);++l.ch},
a9(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.L.a(a)
s=h.a
r=s.gN()
q=A.o(r,r.$ti.i("e.E"))
for(r=s.a,p=r.c,o=s.b,n=0;n<p;++n)for(m=q.length,l=0;l<q.length;q.length===m||(0,A.f)(q),++l){k=q[l]
if(!(k>=0&&k<o.length))return A.a(o,k)
j=o[k].c
i=s.c
if(0>=i.length)return A.a(i,-1)
B.a.j(j,i.pop())}B.a.j(h.c,new A.h("deal",-1,-1,p,B.b,null,B.b,B.c))
p=h.b.A(q.length)
o=q.length
if(!(p>=0&&p<o))return A.a(q,p)
s.r=q[p]
if(r.fx){r=a.length
r=r===o&&r>1}else r=!1
if(r){h.cX(B.a.gm(a),B.a.gI(a))
r=a.length
if(r>=6)h.cX(a[1],a[r-2])}if(s.at.length!==0){s.Q=B.z
s.CW=b+15e3}else h.G(s.r,b)},
cX(a,b){var s,r,q,p,o,n,m,l,k=this.a,j=k.b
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
if(m)p=n}if(p==null){B.a.j(this.c,new A.h("tributeNone",b,a,0,B.b,null,B.b,B.c))
return}B.a.S(s,p)
if(!(a>=0&&a<j.length))return A.a(j,a)
B.a.j(j[a].c,p)
B.a.j(k.at,A.b([a,b],t.t))
B.a.j(this.c,new A.h("tribute",b,a,1,B.b,null,A.b([p],t.Y),A.a5([b,a],t.S)))},
J(a){var s,r,q,p,o=this.a,n=o.b,m=n.length
for(s=o.a.ay,r=a,q=0;q<m;++q){r=B.d.B(r+o.w+m,m)
if(!(r<n.length))return A.a(n,r)
p=n[r]
if(!(p.d===0&&p.e===0))continue
if(s&&o.y.t(0,r))continue
return r}return a},
G(a,b){var s,r,q,p,o=this.a
for(s=o.b,r=s.length,q=0;q<r;++q)s[q].x=!1;++o.ay
o.r=a
o.sar(A.C(t.S))
o.as=null
o.Q=B.h
B.a.j(this.c,new A.h("turn",a,-1,0,B.b,null,B.b,B.c))
this.dZ()
p=o.a.d
o.CW=b+(o.ay<o.dx?Math.max(4,B.d.b7(p,2)):p)*1000},
bw(){var s,r,q,p,o=this.a
for(s=o.e,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q){p=s[q]
B.a.D(o.d,p)}o.saw(A.b([],t.u))
o.sag(A.C(t.S))},
bt(a){var s,r,q,p,o,n,m=this,l=m.a
if(l.e.length!==0){s=l.gN()
r=s.$ti
q=r.i("k(e.E)").a(new A.eN(l))
p=l.y
p=new A.n(s,q,r.i("n<e.E>")).a4(0,p.gac(p))
s=p}else s=!1
if(s){o=l.x
m.bw()
s=l.b
if(!(o>=0&&o<s.length))return A.a(s,o)
s=s[o]
n=s.d===0&&s.e===0?o:m.J(o)
B.a.j(m.c,new A.h("pileWon",o,n,0,B.b,null,B.b,B.c))
m.G(n,a)
return}if(l.e.length===0){s=l.gN()
r=l.y
r=s.a4(0,r.gac(r))
s=r}else s=!1
if(s){l.db=0
l.sag(A.C(t.S))}m.G(m.J(l.r),a)},
cf(a,b,c){var s,r,q,p,o=this.a,n=t.Y,m=A.b([],n)
for(s=this.b,r=this.c,q=0;q<b;++q){if(o.c.length===0){p=o.d
if(p.length===0)break
B.a.a7(p,s)
o.saj(p)
o.saq(A.b([],n))
B.a.j(r,new A.h("reshuffle",-1,-1,o.c.length,B.b,null,B.b,B.c))}p=o.c
if(0>=p.length)return A.a(p,-1)
B.a.j(m,p.pop())}if(m.length===0)return 0
n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
n=n[a]
B.a.D(n.c,m)
n.y=0
n.aP("drawn",m.length)
n=m.length
s=c?"penalty":null
B.a.j(r,new A.h("draw",a,-1,n,B.b,s,m,A.a5([a],t.S)))
return m.length},
aG(a,b){return this.cf(a,b,!1)},
aO(a,b,c){var s,r=this.a,q=r.O(0,a)
if(q<0)return"unknownPlayer"
s=this.ao(q,b,c)
if(s==null)++r.ch
return s},
gba(){var s,r,q,p,o=this.a
switch(o.Q.a){case 1:o=A.a5([o.r],t.S)
break
case 2:o=A.a5([o.as.c],t.S)
break
case 0:s=A.C(t.S)
for(o=o.at,r=o.length,q=0;q<o.length;o.length===r||(0,A.f)(o),++q){p=o[q]
if(0>=p.length)return A.a(p,0)
s.j(0,p[0])}o=s
break
default:o=B.c
break}return o},
ao(a,b,c){var s,r=this
switch(b.h(0,"a")){case"play":s=r.ai(a,b,c)
break
case"draw":s=r.aH(a,b,c)
break
case"pass":s=r.ap(a,b,c)
break
case"react":s=r.dQ(a,b,c)
break
case"call":s=r.bu(a,c)
break
case"report":s=r.eb(a,b,c)
break
case"give":s=r.bH(a,b,c)
break
default:s="unknownAction"
break}return s},
Y(a,b){var s=this.a
if(s.Q!==B.h)return"wrongPhase"
if(s.r!==a)return"notYourTurn"
if(b.h(0,"tn")!=null&&!J.M(b.h(0,"tn"),s.ay))return"stale"
return null},
ai(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.Y(a,b)
if(c!=null)return c
s=d.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=b.h(0,"c")
if(!t.j.b(p)||J.aN(p)||p.length>4)return"empty"
o=A.b([],t.Y)
for(n=p.length,m=0;m<p.length;p.length===n||(0,A.f)(p),++m){l=p[m]
k=B.a.V(q.c,new A.eV(l))
if(k<0)return"notInHand"
j=q.c
if(!(k<j.length))return A.a(j,k)
B.a.j(o,j[k])}i=A.bQ(s.a0(),o)
if(i!=null)return i
h=B.a.gm(o).d
n=h==null
if(!n)j=h===B.T||h===B.U
else j=!1
if(j){g=b.h(0,"g")
j=!0
if(A.aL(g))if(!(g<0)){f=r.length
if(!(g>=f))if(g!==a){if(g>>>0!==g||g>=f)return A.a(r,g)
r=r[g]
r=!(r.d===0&&r.e===0)}else r=j
else r=j}else r=j
else r=j
if(r)return"badTarget"
e=g}else e=-1
if(J.M(b.h(0,"call"),!0)&&q.c.length-o.length===1)d.bu(a,a0)
B.a.am(q.c,B.a.gac(o))
q.Q=0
q.aP("played",o.length)
if(o.length>1)q.u("combos")
if(o.length===4)q.u("quads")
B.a.j(d.c,new A.h("play",a,e,o.length,o,null,B.b,B.c))
if(n){if(!s.a.ay)s.sag(A.C(t.S))
B.a.j(s.e,o)
s.f=null
s.x=a
d.az(a,a0)
d.aX(a)
if(s.Q===B.h)d.bt(a0)
return null}d.bw()
B.a.j(s.d,B.a.gm(o))
s.f=B.a.gm(o)
s.x=a
q.u("powers")
d.e4(a,h,e,a0)
return null},
e4(a,b,c,d){var s,r,q,p,o,n,m,l,k=this,j=null,i=k.a,h=i.b,g=h.length
if(!(a>=0&&a<g))return A.a(h,a)
s=h[a]
if(i.dy)r=b===B.j||b===B.S||b===B.U
else r=!1
if(r){i.dy=!1
q=2}else q=1
switch(b.a){case 0:s.u("attacks")
k.bT(new A.bA(B.j,a,k.J(a),i.a.cy*q),d)
break
case 3:s.u("blocks")
k.bT(new A.bA(B.S,a,k.J(a),q),d)
break
case 2:h=i.gN().gl(0)
g=-i.w
i.w=g
B.a.j(k.c,new A.h("reverse",a,-1,g,B.b,j,B.b,B.c))
k.aF(a,h===2,d)
break
case 4:B.a.j(k.c,new A.h("domination",a,-1,0,B.b,j,B.b,B.c))
k.aF(a,!0,d)
break
case 5:k.aF(a,!1,d)
break
case 1:if(!(c>=0&&c<g))return A.a(h,c)
p=h[c]
o=s.c
s.sak(p.c)
p.sak(o)
p.y=0
s.u("swaps")
B.a.j(k.c,new A.h("swap",a,c,0,B.b,j,B.b,B.c))
k.aF(a,!1,d)
break
case 6:k.cI(a)
s.u("chaos")
k.aF(a,!1,d)
break
case 7:n=Math.min(i.a.db*q,s.c.length)
m=A.b([],t.Y)
for(g=k.b,l=0;l<n;++l){r=s.c
B.a.j(m,B.a.T(r,g.A(r.length)))}if(!(c>=0&&c<h.length))return A.a(h,c)
B.a.D(h[c].c,m)
if(n>0){if(!(c<h.length))return A.a(h,c)
h[c].y=0}s.u("steals")
B.a.j(k.c,new A.h("steal",a,c,n,B.b,j,m,A.a5([a,c],t.S)))
k.aF(a,!1,d)
break}},
cI(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.aB(a),g=t.Y,f=A.b([],g)
for(s=h.length,r=i.a.b,q=0;q<h.length;h.length===s||(0,A.f)(h),++q){p=h[q]
if(!(p>=0&&p<r.length))return A.a(r,p)
B.a.D(f,r[p].c)}s=i.b
B.a.a7(f,s)
o=f.length
n=h.length
m=B.d.bq(o,n)
for(q=0;q<h.length;h.length===n||(0,A.f)(h),++q){p=h[q]
if(!(p>=0&&p<r.length))return A.a(r,p)
o=r[p]
l=A.b([],g)
for(k=0;k<m;++k){if(0>=f.length)return A.a(f,-1)
l.push(f.pop())}o.sak(l)
o.y=0}j=A.o(h,t.S)
B.a.a7(j,s)
for(k=0;g=f.length,g!==0;++k){if(!(k<j.length))return A.a(j,k)
s=j[k]
if(!(s>=0&&s<r.length))return A.a(r,s)
s=r[s].c
if(0>=g)return A.a(f,-1)
B.a.j(s,f.pop())}B.a.j(i.c,new A.h("chaos",a,-1,0,B.b,null,B.b,B.c))},
aF(a,b,c){var s,r=this,q=r.a
r.az(a,c)
r.aX(a)
if(q.Q!==B.h)return
if(b){s=q.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=s.d===0&&s.e===0}else s=!1
r.G(s?a:r.J(a),c)},
ca(a){var s=this.a,r=!1
if(s.a.cx)if(s.ay>=s.db){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=B.a.E(s[a].c,new A.eO())}else s=r
else s=r
return s},
bT(a,b){var s,r,q,p=this,o=p.a
o.as=a
s=a.a===B.j
r=s?"attack":"block"
q=a.c
B.a.j(p.c,new A.h(r,a.b,q,a.d,B.b,null,B.b,B.c))
r=o.b
if(!(q>=0&&q<r.length))return A.a(r,q)
if(!B.a.E(r[q].c,new A.eY()))s=s&&p.ca(q)
else s=!0
if(s){o.Q=B.L
o.CW=b+o.a.e*1000}else p.bI(b)},
bI(a){var s,r,q,p,o=this,n=o.a,m=n.as
m.toString
n.Q=B.h
n.as=null
s=m.c
r=m.b
q=o.c
if(m.a===B.j){m=m.d
o.aG(s,m)
B.a.j(q,new A.h("attackHit",r,s,m,B.b,null,B.b,B.c))}else{B.a.j(q,new A.h("blocked",r,s,0,B.b,null,B.b,B.c))
for(m=m.d,p=1;p<m;++p)s=o.J(s)}o.az(r,a)
o.aX(r)
if(n.Q!==B.h)return
o.G(o.J(s),a)},
dQ(a,b,c){var s,r,q,p,o=this,n=null,m=o.a,l=m.as
if(m.Q!==B.L||l==null)return"wrongPhase"
if(l.c!==a)return"notYourTurn"
s=m.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
switch(b.h(0,"k")){case"accept":o.bI(c)
return n
case"shield":q=B.a.V(r.c,new A.eW())
if(q<0)return"noShield"
p=B.a.T(r.c,q)
B.a.j(m.d,p)
m.f=p
m.Q=B.h
m.as=null
r.u("played")
r.u("shields")
s=l.b
B.a.j(o.c,new A.h("shield",a,s,0,A.b([p],t.Y),n,B.b,B.c))
o.az(s,c)
o.az(a,c)
o.aX(s)
if(m.Q!==B.h)return n
o.G(r.d===0&&r.e===0?a:o.J(a),c)
return n
case"stack":if(l.a!==B.j||!o.ca(a))return"cannotStack"
s=r.c
p=B.a.T(s,B.a.V(s,new A.eX()))
B.a.j(m.d,p)
m.f=p
m.Q=B.h
r.u("played")
r.u("attacks")
B.a.j(o.c,new A.h("play",a,-1,1,A.b([p],t.Y),n,B.b,B.c))
s=l.b
o.az(s,c)
o.aX(s)
if(m.Q!==B.h)return n
o.bT(new A.bA(B.j,a,o.J(a),l.d+m.a.cy),c)
return n}return"unknownAction"},
aH(a,b,c){var s,r,q,p,o,n,m=this,l=m.Y(a,b)
if(l!=null)return l
s=m.a
r=s.a
q=s.b
if(!(a>=0&&a<q.length))return A.a(q,a)
p=q[a]
q=r.ch
if(q===B.X)return"drawDisabled"
if(s.z.a!==0)return"alreadyDrew"
if(!r.CW&&A.bp(s.a0(),p.c).length!==0)return"canPlay"
if(s.c.length===0&&s.d.length===0)return"noCards"
p.Q=0
o=q===B.am?5:1
for(n=0;n<o;++n){if(m.aG(a,1)===0)break
s.z.j(0,B.a.gI(p.c).a)
if(A.bp(s.a0(),p.c).length!==0)return null}s.y.j(0,a)
B.a.j(m.c,new A.h("pass",a,-1,0,B.b,"drew",B.b,B.c))
m.bt(c)
return null},
ap(a,b,c){var s,r,q,p=this,o=p.Y(a,b)
if(o!=null)return o
s=p.a
r=!1
if(s.e.length===0)if(s.z.a===0){r=s.a0()
q=s.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q=A.bp(r,q[a].c).length!==0
r=q}if(r)return"mustLead"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
s.y.j(0,a)
B.a.j(p.c,new A.h("pass",a,-1,0,B.b,null,B.b,B.c))
p.bt(c)
return null},
az(a,b){var s,r,q=this.a,p=q.b
if(!(a>=0&&a<p.length))return A.a(p,a)
s=p[a]
p=q.a
if(p.dx)r=!(s.d===0&&s.e===0)||s.c.length!==1||s.x
else r=!0
if(r)return
s.y=b+p.fr
B.a.j(this.c,new A.h("lastCard",a,-1,0,B.b,null,B.b,B.c))},
bu(a,b){var s,r=this.a,q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
s=q[a]
if(!r.a.dx)return"ruleDisabled"
if(!(s.d===0&&s.e===0))return"notActive"
if(s.y>b)s.y=0
else{q=!1
if(r.Q===B.h)if(r.r===a){q=s.c.length
q=q>=2&&q<=5&&!s.x}if(q)s.x=!0
else return"cannotCall"}B.a.j(this.c,new A.h("called",a,-1,0,B.b,null,B.b,B.c))
return null},
eb(a,b,c){var s,r,q,p,o=this.a,n=b.h(0,"g"),m=o.a
if(!m.dx)return"ruleDisabled"
if(!A.aL(n)||n<0||n>=o.b.length||n===a)return"badTarget"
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
q.u("reports")
m=m.dy
B.a.j(this.c,new A.h("reported",a,n,m,B.b,null,B.b,B.c))
this.cf(n,m,!0)
return null},
bH(a,b,c){var s,r,q,p=this.a
if(p.Q!==B.z)return"wrongPhase"
s=B.a.V(p.at,new A.eT(a))
if(s<0)return"notYourTurn"
r=p.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=B.a.V(r[a].c,new A.eU(b))
if(q<0)return"notInHand"
this.cj(s,q,c)
return null},
cj(a,b,c){var s,r,q,p,o,n=this.a,m=B.a.T(n.at,a),l=n.b
if(0>=m.length)return A.a(m,0)
s=m[0]
if(!(s>=0&&s<l.length))return A.a(l,s)
r=B.a.T(l[s].c,b)
if(1>=m.length)return A.a(m,1)
s=m[1]
if(!(s>=0&&s<l.length))return A.a(l,s)
B.a.j(l[s].c,r)
s=m.length
if(0>=s)return A.a(m,0)
l=m[0]
if(1>=s)return A.a(m,1)
s=m[1]
q=A.b([r],t.Y)
p=m.length
if(0>=p)return A.a(m,0)
o=m[0]
if(1>=p)return A.a(m,1)
B.a.j(this.c,new A.h("tribute",l,s,1,B.b,null,q,A.a5([o,m[1]],t.S)))
if(n.at.length===0)this.G(n.r,c)},
df(a){var s=this,r=s.a,q=r.Q
if(q===B.E||q===B.C)return!1
if(a>=r.cx){B.a.j(s.c,new A.h("timeUp",-1,-1,0,B.b,null,B.b,B.c))
s.aI();++r.ch
return!0}if(a<r.CW)return!1
switch(q.a){case 2:s.bI(a)
break
case 0:s.bD(a)
break
default:s.a5(a)}++r.ch
return!0},
bD(a){var s,r,q,p,o,n=this.a,m=n.b
n=B.a.gm(n.at)
if(0>=n.length)return A.a(n,0)
n=n[0]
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
if(m<p)r=q}this.cj(0,r,a)},
a5(a){var s,r,q,p,o,n,m,l=this,k=l.a,j=k.r,i=k.b
if(!(j>=0&&j<i.length))return A.a(i,j)
s=i[j]
i=s.Q
B.a.j(l.c,new A.h("timeout",j,-1,0,B.b,null,B.b,B.c))
if(l.ap(j,B.D,a)!=null){r=A.bp(k.a0(),s.c)
q=A.j(r)
p=q.i("n<1>")
o=A.o(new A.n(r,q.i("k(1)").a(new A.eZ()),p),p.i("e.E"))
B.a.R(o,new A.f_())
n=J.ay(B.a.gm(o))
m=B.a.bd(l.aB(j),new A.f0(j))
r=t.z
l.ai(j,A.q(["c",A.b([n.gF()],t.s),"g",m],r,r),a)}s.Q=i+1},
aB(a){var s,r,q,p=this.a,o=p.b,n=o.length,m=A.b([],t.t)
for(s=0;s<n;++s){r=B.d.B(a+s*(p.w+n),n)
if(!(r<o.length))return A.a(o,r)
q=o[r]
if(q.d===0&&q.e===0)m.push(r)}return m},
aX(a){var s,r,q,p,o,n,m=this,l=m.a
for(s=m.aB(a),r=s.length,q=l.b,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){o=s[p]
if(!(o>=0&&o<q.length))return A.a(q,o)
if(q[o].c.length===0)m.bS(o)}s=l.gN()
n=A.o(s,s.$ti.i("e.E"))
s=n.length
if(s>1)return
if(s===1)m.bS(B.a.gm(n))
m.bA()},
bS(a){var s,r,q
A.d(a)
s=this.a
B.a.j(s.fx,a)
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r=r[a]
q=s.fx.length
r.d=q
r.y=0
B.a.j(this.c,new A.h("finish",a,-1,q,B.b,null,B.b,B.c))},
aI(){var s=this,r=s.a,q=s.aB(r.r),p=A.o(q,t.S)
B.a.R(p,new A.eQ(r,new A.eR(r),q))
B.a.U(p,s.ge3())
s.bA()},
bA(){var s,r,q,p,o,n,m,l=this.a,k=l.fx.length
l.as=null
l.sar(A.C(t.S))
l.Q=B.E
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
if(p){n=B.a.gI(l.fx)
if(!(n>=0&&n<s.length))return A.a(s,n)
s[n].e=l.ax}n=this.c
B.a.j(n,new A.h("roundEnd",-1,-1,l.ax,B.b,null,B.b,B.c))
if(p){q=A.j(s)
m=new A.n(s,q.i("k(1)").a(new A.eP()),q.i("n<1>")).gl(0)===1}else m=l.ax>=q.f
if(m){l.Q=B.C
B.a.j(n,new A.h("gameEnd",-1,-1,0,B.b,null,B.b,B.c))}},
dZ(){var s,r=this.a,q=r.a,p=q.k1
if(p.a===0||q.k2===0||r.fr>=8||r.ay<3)return
s=this.b
if(s.A(100)>=q.k2)return
this.eE(p.M(0,s.A(p.a)))},
eE(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,e=f.a,d=f.aB(e.r),c=d.length;++e.fr
s=e.b
r=e.r
if(!(r>=0&&r<s.length))return A.a(s,r)
s[r].u("events")
r=f.c
B.a.j(r,new A.h("event",e.r,-1,0,B.b,a.b,B.b,B.c))
switch(a.a){case 0:for(s=d.length,q=0;q<d.length;d.length===s||(0,A.f)(d),++q)f.aG(d[q],2)
break
case 1:e.w=-e.w
break
case 2:f.cI(e.r)
break
case 3:p=B.a.gm(d)
for(r=d.length,o=s.length,q=0;q<r;++q){n=d[q]
if(!(n>=0&&n<o))return A.a(s,n)
m=s[n].c.length
if(!(p>=0&&p<o))return A.a(s,p)
if(m<s[p].c.length)p=n}f.aG(p,1)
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
for(l=d.length,k=f.b,q=0;q<d.length;d.length===l||(0,A.f)(d),++q){n=d[q]
if(!(n>=0&&n<s.length))return A.a(s,n)
j=s[n].c
m.push(B.a.T(j,k.A(j.length)))}for(l=t.S,i=0;i<c;i=h){h=i+1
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
B.a.j(r,new A.h("gift",k,g,1,B.b,null,j,A.a5([d[i],g],l)))}break}}}
A.eN.prototype={
$1(a){return A.d(a)!==this.a.x},
$S:3}
A.eV.prototype={
$1(a){return t.U.a(a).gF()===this.a},
$S:0}
A.eO.prototype={
$1(a){return t.U.a(a).d===B.j},
$S:0}
A.eY.prototype={
$1(a){return t.U.a(a).d===B.H},
$S:0}
A.eW.prototype={
$1(a){return t.U.a(a).d===B.H},
$S:0}
A.eX.prototype={
$1(a){return t.U.a(a).d===B.j},
$S:0}
A.eT.prototype={
$1(a){t.L.a(a)
if(0>=a.length)return A.a(a,0)
return a[0]===this.a},
$S:12}
A.eU.prototype={
$1(a){return t.U.a(a).gF()===this.a.h(0,"c")},
$S:0}
A.eZ.prototype={
$1(a){return t.v.a(a).length===1},
$S:7}
A.f_.prototype={
$2(a,b){var s=t.v
s.a(a)
s.a(b)
return B.d.H(J.ay(a).gbm(),J.ay(b).gbm())},
$S:27}
A.f0.prototype={
$1(a){return A.d(a)!==this.a},
$S:3}
A.eR.prototype={
$1(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.a_(s[a].c,0,new A.eS(),t.S)},
$S:2}
A.eS.prototype={
$2(a,b){return A.d(a)+t.U.a(b).gbm()},
$S:10}
A.eQ.prototype={
$2(a,b){var s,r,q,p
A.d(a)
A.d(b)
s=this.a.b
r=s.length
if(!(a>=0&&a<r))return A.a(s,a)
q=s[a].c.length
if(!(b>=0&&b<r))return A.a(s,b)
p=B.d.H(q,s[b].c.length)
if(p===0){s=this.b
p=J.ax(s.$1(a),s.$1(b))}if(p===0){s=this.c
p=B.d.H(B.a.O(s,a),B.a.O(s,b))}return p},
$S:4}
A.eP.prototype={
$1(a){return t.k.a(a).e===0},
$S:9}
A.f1.prototype={
$1(a){var s=this.a
return J.M(s.$1(a),0)?1048576:s.$1(a)},
$S:2}
A.f2.prototype={
$2(a,b){var s,r,q,p,o=this
A.d(a)
A.d(b)
s=o.a
if(s.go){r=o.b
q=J.ax(r.$1(b),r.$1(a))}else q=0
if(q===0&&s.id){s=o.c
r=o.d
p=s.h(0,r.$1(b))
p.toString
s=s.h(0,r.$1(a))
s.toString
q=B.d.H(p,s)
if(q===0)q=J.ax(r.$1(a),r.$1(b))}if(q===0){s=o.e
q=J.ax(s.$1(b),s.$1(a))}if(q===0){s=o.f
q=J.ax(s.$1(b),s.$1(a))}if(q===0){s=o.r
q=J.ax(s.$1(a),s.$1(b))}return q===0?B.d.H(a,b):q},
$S:4}
A.f6.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].f},
$S:2}
A.f4.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].r},
$S:2}
A.f5.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].w},
$S:2}
A.f3.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].e},
$S:2}
A.f7.prototype={
$1(a){var s=this.a.c
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].b},
$S:2}
A.cP.prototype={
a9(a,b){var s,r,q,p
t.L.a(a)
s=this.a
r=s.b.length
q=s.c
p=A.bE(q,0,A.aY(B.d.bq(q.length,r)*r,"count",t.S),A.j(q).c).bj(0)
s.saj(A.b([],t.Y))
this.b4(p)
this.aY(b)},
aY(a){var s,r,q,p,o,n=this.a;++n.ay
n.Q=B.h
s=A.b([],t.u)
for(r=n.b,q=r.length,p=t.Y,o=0;o<r.length;r.length===q||(0,A.f)(r),++o)s.push(A.b([],p))
n.sb_(s)
s=t.S
n.saZ(A.C(s))
n.sag(A.C(s))
s=n.gN()
n.sb0(A.fp(s,s.$ti.i("e.E")))
n.r=n.gN().gm(0)
n.CW=a+n.a.d*1000},
gba(){var s=this.a
return s.Q===B.h?s.p1:B.c},
ao(a,b,c){var s
if(!J.M(b.h(0,"a"),"flip"))return"unknownAction"
s=this.a
if(s.Q!==B.h)return"wrongPhase"
if(!s.p1.t(0,a))return"notYourTurn"
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
this.ck(a,c)
return null},
ck(a,b){var s,r,q,p,o,n=this.a,m=n.b
if(!(a>=0&&a<m.length))return A.a(m,a)
s=m[a].c
r=n.k4
if(!(a<r.length))return A.a(r,a)
q=r[a]
if(q.length!==0){p=n.a.p2.t(0,B.a1)?2:1
for(;;){if(!(p>0&&s.length>1))break
if(0>=s.length)return A.a(s,-1)
o=s.pop()
B.a.j(q,o)
n.ok.j(0,o.a);--p}}if(0>=s.length)return A.a(s,-1)
o=s.pop()
B.a.j(q,o)
n.p1.S(0,a)
if(!(a<m.length))return A.a(m,a)
m[a].u("played")
B.a.j(this.c,new A.h("flip",a,-1,q.length,A.b([o],t.Y),null,B.b,B.c))
if(n.p1.a===0)this.dL(b)},
dL(a){var s,r,q,p,o,n,m=this,l=m.a,k=A.b([],t.t)
for(s=l.gN(),r=s.$ti,s=new A.ap(s.a(),r.i("ap<1>")),r=r.c;s.n();){q=s.b
if(q==null)q=r.a(q)
if(!l.y.t(0,q))k.push(q)}p=new A.y(k,t.dF.a(new A.dQ(l)),t.fV).a6(0,B.ae)
s=t.dD
o=A.o(new A.n(k,t.fT.a(new A.dR(l,p)),s),s.i("e.E"))
if(o.length===1)return m.cS(B.a.gm(o),a)
k=A.j(o)
s=k.i("n<1>")
n=A.fp(new A.n(o,k.i("k(1)").a(new A.dS(l)),s),s.i("e.E"))
if(n.a<2){k=A.d0(n,t.S)
if(k==null){k=m.b.A(o.length)
if(!(k>=0&&k<o.length))return A.a(o,k)
k=o[k]}return m.cS(k,a)}l.sb0(n)
k=A.C(t.S)
for(s=l.gN(),r=s.$ti,s=new A.ap(s.a(),r.i("ap<1>")),r=r.c;s.n();){q=s.b
if(q==null)q=r.a(q)
if(!n.t(0,q))k.j(0,q)}l.sag(k)
l.CW=a+l.a.d*1000
for(k=A.kb(n,n.r,A.v(n).c),s=l.b,r=k.$ti.c;k.n();){q=k.d
if(q==null)q=r.a(q)
if(q>>>0!==q||q>=s.length)return A.a(s,q)
s[q].u("wars")}B.a.j(m.c,new A.h("war",-1,-1,p,B.b,null,B.b,B.c))},
cS(a,b){var s,r,q,p,o,n,m=this,l=m.a,k=A.b([],t.Y)
for(s=l.k4,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)B.a.D(k,s[q])
B.a.a7(k,m.b)
s=l.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a].c
A.j(r).i("e<1>").a(k)
r.$flags&1&&A.W(r,"insertAll",2)
p=r.length
A.lU(0,0,p,"index")
o=k.length
r.length=p+o
B.a.c3(r,o,r.length,r,0)
B.a.dl(r,0,o,k)
l.sb_(A.b([],t.u))
r=t.S
l.saZ(A.C(r))
l.sag(A.C(r))
B.a.j(m.c,new A.h("take",a,-1,k.length,B.b,null,B.b,B.c))
k=l.gN()
k=A.o(k,k.$ti.i("e.E"))
r=k.length
q=0
for(;q<k.length;k.length===r||(0,A.f)(k),++q){n=k[q]
if(!(n>=0&&n<s.length))return A.a(s,n)
if(s[n].c.length===0)m.bE(n,"empty")}if(!m.aL())m.aY(b)},
b8(a){var s,r=this.a,q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q=q[a].c.length
r=r.k4
s=r.length
if(s===0)r=0
else{if(!(a<s))return A.a(r,a)
r=r[a].length}return-q-r},
a5(a){var s,r,q,p,o,n=this.a,m=n.p1
m=A.o(m,A.v(m).c)
s=m.length
n=n.b
r=this.c
q=0
for(;q<m.length;m.length===s||(0,A.f)(m),++q){p=m[q]
if(!(p>=0&&p<n.length))return A.a(n,p)
o=n[p].Q
B.a.j(r,new A.h("timeout",p,-1,0,B.b,null,B.b,B.c))
this.ck(p,a)
if(!(p<n.length))return A.a(n,p)
n[p].Q=o+1}}}
A.dQ.prototype={
$1(a){var s
A.d(a)
s=this.a.k4
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.gI(s[a]).c},
$S:2}
A.dR.prototype={
$1(a){var s
A.d(a)
s=this.a.k4
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.gI(s[a]).c===this.b},
$S:3}
A.dS.prototype={
$1(a){var s
A.d(a)
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a].c.length!==0},
$S:3}
A.cR.prototype={
a9(a,b){var s,r,q,p,o,n,m
t.L.a(a)
s=this.a
r=A.b([],t.p)
for(q=s.b,p=q.length,o=s.a.c,n=t.S,m=0;m<q.length;q.length===p||(0,A.f)(q),++m)r.push(A.am(o,0,!1,n))
s.sbe(r)
r=this.b.A(q.length)
s.p3=0
this.G(r,b)},
ao(a,b,c){var s,r,q,p,o=this,n=o.Y(a,b)
if(n!=null)return n
s=o.a
switch(b.h(0,"a")){case"roll":if(s.p3>0)return"alreadyRolled"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
o.cM(a,c)
return null
case"move":if(s.p3===0)return"mustRoll"
q=b.h(0,"h")
r=!0
if(A.aL(q))if(!(q<0)){r=s.p2
if(!(a>=0&&a<r.length))return A.a(r,a)
r=q>=r[a].length}if(r)return"badTarget"
p=A.dN(s.p2,a,q,s.p3,s.a.p2.t(0,B.y))
if(p<0)return"cannotMove"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
o.bL(a,q,p,c)
return null}return"unknownAction"},
cM(a,b){var s,r,q,p,o,n,m,l=this,k=l.a,j=1+l.b.A(6)
k.p3=j
s=l.c
B.a.j(s,new A.h("roll",a,-1,j,B.b,null,B.b,B.c))
if(k.p3===6){j=k.b
if(!(a>=0&&a<j.length))return A.a(j,a)
j[a].u("sixes")}j=k.a
r=j.p2
q=A.jr(k.p2,a,k.p3,r.t(0,B.y))
p=q.length
if(p===0){B.a.j(s,new A.h("pass",a,-1,0,B.b,"stuck",B.b,B.c))
l.c8(a,b)}else{s=A.C(t.S)
for(o=0;o<q.length;q.length===p||(0,A.f)(q),++o){n=q[o]
m=k.p2
if(!(a>=0&&a<m.length))return A.a(m,a)
m=m[a]
if(!(n<m.length))return A.a(m,n)
s.j(0,m[n])}if(s.a===1)l.bL(a,B.a.gm(q),A.dN(k.p2,a,B.a.gm(q),k.p3,r.t(0,B.y)),b)
else k.CW=b+j.d*1000}},
bL(a,b,c,d){var s,r,q,p,o,n,m,l,k,j=this,i=j.a,h=i.b,g=h.length,f=i.p2
if(!(a>=0&&a<f.length))return A.a(f,a)
f=f[a]
if(!(b>=0&&b<f.length))return A.a(f,b)
s=f[b]
J.j0(f,b,c)
if(!(a<h.length))return A.a(h,a)
h[a].u("played")
f=j.c
B.a.j(f,new A.h("move",a,b,c,B.b,""+s,B.b,B.c))
r=A.np(a,g,c)
q=g===2
p=r>=0
o=0
for(;;){if(!(o<g&&p))break
A:{if(o===a)break A
n=o*2
m=0
for(;;){l=i.p2
if(!(o<l.length))return A.a(l,o)
l=l[o]
if(!(m<l.length))break
B:{l=l[m]
if(l<1||l>56)k=-1
else k=B.d.B((q?n:o)*14+l-1,56)
if(k!==r)break B
B.a.j(f,new A.h("capture",a,o,m,B.b,""+l,B.b,B.c))
l=i.p2
if(!(o<l.length))return A.a(l,o)
J.j0(l[o],m,0)
if(!(a<h.length))return A.a(h,a)
h[a].u("captures")}++m}}++o}if(c===62){B.a.j(f,new A.h("home",a,-1,b,B.b,null,B.b,B.c))
h=i.p2
if(!(a<h.length))return A.a(h,a)
if(J.j2(h[a],new A.ef())){j.ab(a)
if(j.aL())return}}j.c8(a,d)},
c8(a,b){var s,r=this.a
if(r.p3===6){s=r.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=s.d===0&&s.e===0}else s=!1
s=s?a:this.J(a)
r.p3=0
this.G(s,b)
return null},
b8(a){var s=this.a.p2
if(!(a>=0&&a<s.length))return A.a(s,a)
return-J.l4(s[a],0,new A.eg(),t.S)},
a5(a){var s,r,q,p,o=this,n=o.a,m=n.r,l=n.b
if(!(m>=0&&m<l.length))return A.a(l,m)
s=l[m].Q
r=n.ay
B.a.j(o.c,new A.h("timeout",m,-1,0,B.b,null,B.b,B.c))
if(n.p3===0)o.cM(m,a)
if(n.Q===B.h&&n.ay===r&&n.p3>0){q=n.a.p2
p=B.a.gm(A.jr(n.p2,m,n.p3,q.t(0,B.y)))
o.bL(m,p,A.dN(n.p2,m,p,n.p3,q.t(0,B.y)),a)}if(!(m<l.length))return A.a(l,m)
l[m].Q=s+1}}
A.ef.prototype={
$1(a){return A.d(a)===62},
$S:3}
A.eg.prototype={
$2(a,b){return A.d(a)+A.d(b)},
$S:4}
A.d7.prototype={
a9(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
t.L.a(a)
s=g.a
r=s.gN()
q=A.o(r,r.$ti.i("e.E"))
for(r=s.a.c,p=s.b,o=0;o<r;++o)for(n=q.length,m=0;m<q.length;q.length===n||(0,A.f)(q),++m){l=q[m]
if(!(l>=0&&l<p.length))return A.a(p,l)
k=p[l].c
j=s.c
if(0>=j.length)return A.a(j,-1)
B.a.j(k,j.pop())}p=g.c
B.a.j(p,new A.h("deal",-1,-1,r,B.b,null,B.b,B.c))
i=B.a.eK(s.c,new A.ft())
h=B.a.T(s.c,i)
r=t.Y
s.saw(A.b([A.b([h],r)],t.u))
B.a.j(p,new A.h("flipFirst",-1,-1,0,A.b([h],r),null,B.b,B.c))
r=g.b.A(q.length)
if(!(r>=0&&r<q.length))return A.a(q,r)
g.aa(q[r],b)},
dH(a){var s=this.a
if(s.a.p2.t(0,B.J)){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=B.a.E(s[a].c,new A.fr(this))}else s=!1
return s},
aa(a,b){var s=this
s.G(a,b)
if(s.a.id>0&&!s.dH(a))s.cC(b)},
cC(a){var s,r,q,p,o=this,n=o.a,m=n.r,l=n.id,k=n.a.a.c===B.l&&n.k1===2
n.k1=n.id=0
o.aG(m,l)
B.a.j(o.c,new A.h("attackHit",n.x,m,l,B.b,null,B.b,B.c))
if(k){s=n.a0()
r=n.b
if(!(m>=0&&m<r.length))return A.a(r,m)
r=A.bp(s,r[m].c).length!==0
s=r}else s=!1
if(s){o.G(m,a)
s=A.C(t.S)
r=n.b
if(!(m>=0&&m<r.length))return A.a(r,m)
r=r[m].c
q=r.length
p=0
for(;p<r.length;r.length===q||(0,A.f)(r),++p)s.j(0,r[p].a)
n.sar(s)
return}o.aa(o.J(m),a)},
ai(a,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=null,b=d.Y(a,a0)
if(b!=null)return b
s=d.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=d.aA(a,a0.h(0,"c"))
if(p==null)return"notInHand"
o=A.bQ(s.a0(),p)
if(o!=null)return o
n=B.a.V(p,new A.fs(s))
if(n>0){r=A.j(p).c.a(B.a.T(p,n))
p.$flags&1&&A.W(p,"insert",2)
p.splice(0,0,r)}m=B.a.gm(p)
l=A.cJ(m)
k=a0.h(0,"s")
j=A.aL(k)&&k>=0&&k<=3
r=l.e
if(r&&!j&&q.c.length>1)return"needSuit"
if(J.M(a0.h(0,"call"),!0)&&q.c.length-p.length===1)d.bu(a,a1)
d.by(a,p)
B.a.j(s.e,p)
if(r)i=j?k:d.b.A(4)
else i=-1
s.go=i
s.x=a
while(i=s.e,i.length>5)B.a.D(s.d,B.a.T(i,0))
i=l.a
h=i>0
if(h)q.u("attacks")
if(h&&s.id>0)q.u("stacks")
if(i>=6)q.u("bigPlus")
if(i>=15)q.u("plus15")
if(h||l.b||l.c||r||l.d)q.u("powers")
g=p.length
r=r?""+s.go:c
f=d.c
B.a.j(f,new A.h("play",a,-1,g,p,r,B.b,B.c))
if(h){s.id+=i
s.k1=i}if(q.c.length===0){if(m.e!=null&&m.b==null&&s.a.p2.t(0,B.N))d.bE(a,"black")
else d.ab(a)
if(d.aL())return c}d.az(a,a1)
r=l.c
if(r){i=-s.w
s.w=i
B.a.j(f,new A.h("reverse",a,-1,i,B.b,c,B.b,B.c))}if(h)B.a.j(f,new A.h("attack",a,d.J(a),s.id,B.b,c,B.b,B.c))
if(q.d===0&&q.e===0)if(!l.d)r=r&&s.gN().gl(0)===2
else r=!0
else r=!1
if(r)d.aa(a,a1)
else if(l.b){e=d.J(a)
B.a.j(f,new A.h("blocked",a,e,0,B.b,c,B.b,B.c))
d.aa(d.J(e),a1)}else d.aa(d.J(a),a1)
return c},
aH(a,b,c){var s,r,q,p,o,n=this,m=n.Y(a,b)
if(m!=null)return m
s=n.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
if(s.z.a!==0)return"alreadyDrew"
q.Q=0
if(s.id>0){n.cC(c)
return null}p=s.a.p2.t(0,B.O)?10:1
for(r=t.S,o=0;o<p;++o){if(n.aG(a,1)===0)break
s.sar(A.a5([B.a.gI(q.c).a],r))
if(A.bp(s.a0(),q.c).length!==0)return null}B.a.j(n.c,new A.h("pass",a,-1,0,B.b,"drew",B.b,B.c))
n.aa(n.J(a),c)
return null},
ap(a,b,c){var s,r=this,q=r.Y(a,b)
if(q!=null)return q
s=r.a
if(s.z.a===0)return"mustDraw"
s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s[a].Q=0
B.a.j(r.c,new A.h("pass",a,-1,0,B.b,null,B.b,B.c))
r.aa(r.J(a),c)
return null},
a5(a){var s,r,q=this,p=q.a,o=p.r,n=p.b
if(!(o>=0&&o<n.length))return A.a(n,o)
s=n[o].Q
r=p.ay
B.a.j(q.c,new A.h("timeout",o,-1,0,B.b,null,B.b,B.c))
if(p.z.a===0)q.aH(o,B.D,a)
if(p.Q===B.h&&p.ay===r)q.ap(o,B.D,a)
if(!(o<n.length))return A.a(n,o)
n[o].Q=s+1}}
A.ft.prototype={
$1(a){var s
t.U.a(a)
s=A.cJ(a)
return a.e==null&&s.a===0&&!s.b&&!s.c&&!s.d&&!s.e},
$S:0}
A.fr.prototype={
$1(a){return A.cJ(t.U.a(a)).a===this.a.a.k1},
$S:0}
A.fs.prototype={
$1(a){t.U.a(a)
return A.bQ(this.a.a0(),A.b([a],t.Y))==null},
$S:0}
A.d8.prototype={
a9(a,b){var s,r,q,p=this
t.L.a(a)
s=p.a
p.b4(s.c)
for(s=s.b,r=0;q=s.length,r<q;++r)p.cF(r)
p.G(p.b.A(q),b)},
cF(a){var s,r,q,p,o,n,m,l,k,j=this.a,i=A.z(t.S,t.v),h=j.b
if(!(a>=0&&a<h.length))return A.a(h,a)
s=h[a].c
r=s.length
q=t.Y
p=0
for(;p<s.length;s.length===r||(0,A.f)(s),++p){o=s[p]
n=o.c
m=i.h(0,n)
if(m==null){m=A.b([],q)
i.k(0,n,m)
n=m}else n=m
B.a.j(n,o)}for(s=i.$ti.i("ac<2>"),r=s.i("k(e.E)").a(new A.fv()),q=new A.ac(i,s).gv(0),s=new A.Z(q,r,s.i("Z<e.E>")),r=this.c;s.n();){n=q.gq()
if(!(a<h.length))return A.a(h,a)
m=h[a].c
l=J.a8(n)
k=A.j(m).i("k(1)").a(l.gac(n))
m.$flags&1&&A.W(m,16)
B.a.cK(m,k,!0)
B.a.D(j.d,n)
B.a.j(j.k3,l.gm(n).c)
B.a.j(r,new A.h("quads",a,-1,l.gm(n).c,n,null,B.b,B.c))}},
ao(a,b,c){var s
switch(b.h(0,"a")){case"play":s=this.ai(a,b,c)
break
case"doubt":s=this.ce(a,b,c)
break
default:s="unknownAction"
break}return s},
ai(a,b,c){var s,r,q,p,o,n,m=this,l=m.Y(a,b)
if(l!=null)return l
s=m.a
r=s.x
q=m.aA(a,b.h(0,"c"))
if(q==null)return"notInHand"
p=s.k2
if(p===0){o=b.h(0,"r")
if(!A.aL(o)||o<2||o>14)return"needRank"
if(B.a.t(s.k3,o))return"deadRank"
p=o}if(r>=0){n=s.b
if(!(r<n.length))return A.a(n,r)
n=n[r]
n=n.d===0&&n.e===0&&n.c.length===0}else n=!1
if(n){m.ab(r)
if(m.aL())return null}m.by(a,q)
B.a.j(s.e,q)
s.k2=p
s.x=a
B.a.j(m.c,new A.h("lay",a,-1,q.length,B.b,""+p,q,A.a5([a],t.S)))
m.G(m.J(a),c)
return null},
ce(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=h.x
if(h.Q!==B.h)return"wrongPhase"
if(h.k2===0||g<0)return"nothingToDoubt"
if(a!==g){s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s=!(s.d===0&&s.e===0)}else s=!0
if(s)return"badTarget"
if(b.h(0,"v")!=null&&!J.M(b.h(0,"v"),h.e.length))return"stale"
r=B.a.gI(h.e)
q=J.l3(r,new A.fu(h))
p=q?g:a
s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
o=s[a]
o.Q=0
o.u(q?"caught":"wrongDoubts")
o=q?1:0
n=i.c
B.a.j(n,new A.h("doubt",a,g,o,r,""+h.k2,B.b,B.c))
o=A.b([],t.Y)
for(m=h.e,l=m.length,k=0;k<m.length;m.length===l||(0,A.f)(m),++k)B.a.D(o,m[k])
h.saw(A.b([],t.u))
h.k2=0
h.x=-1
if(!q){if(!(g>=0&&g<s.length))return A.a(s,g)
m=s[g].c.length===0}else m=!1
if(m)i.ab(g)
if(!(p>=0&&p<s.length))return A.a(s,p)
B.a.D(s[p].c,o)
B.a.j(n,new A.h("pickup",p,-1,o.length,B.b,null,o,A.a5([p],t.S)))
i.cF(p)
if(!(p<s.length))return A.a(s,p)
if(s[p].c.length===0)i.ab(p)
if(i.aL())return null
j=q?a:g
if(!(j>=0&&j<s.length))return A.a(s,j)
s=s[j]
i.G(s.d===0&&s.e===0?j:i.J(j),c)
return null},
a5(a){var s,r,q,p,o,n=this,m=n.a,l=m.r,k=m.b
if(!(l>=0&&l<k.length))return A.a(k,l)
s=k[l]
r=s.c
s=s.Q
B.a.j(n.c,new A.h("timeout",l,-1,0,B.b,null,B.b,B.c))
q=A.j(r)
p=A.d0(new A.n(r,q.i("k(1)").a(new A.fw(m)),q.i("n<1>")),t.U)
if(m.k2>0&&p==null)n.ce(l,B.D,a)
else{o=p==null?B.a.gm(r):p
q=t.z
n.ai(l,A.q(["c",A.b([o.gF()],t.s),"r",o.c],q,q),a)}if(!(l<k.length))return A.a(k,l)
k[l].Q=s+1}}
A.fv.prototype={
$1(a){return t.v.a(a).length===4},
$S:7}
A.fu.prototype={
$1(a){return t.U.a(a).c!==this.a.k2},
$S:0}
A.fw.prototype={
$1(a){return t.U.a(a).c===this.a.k2},
$S:0}
A.cp.prototype={
gaN(){var s=this.a.RG.h(0,"tr")
return s==null?-1:s},
bP(a,b){},
gb9(){var s,r,q,p,o,n=this.a,m=n.b.length,l=n.RG.h(0,"lead")
if(l==null)l=0
s=A.b([],t.Y)
for(r=0;r<m;++r){q=n.k4
p=q.length
if(p===m){o=B.d.B(l+r,m)
if(!(o<p))return A.a(q,o)
o=q[o].length!==0}else o=!1
if(o){o=B.d.B(l+r,m)
if(!(o<p))return A.a(q,o)
s.push(B.a.gm(q[o]))}}return s},
b5(){var s,r,q,p,o=this.a,n=A.b([],t.u)
for(s=o.b,r=s.length,q=t.Y,p=0;p<s.length;s.length===r||(0,A.f)(s),++p)n.push(A.b([],q))
o.sb_(n)
o.saZ(A.C(t.S))
return o},
bO(a,b){var s
this.b5()
s=this.a.RG
s.k(0,"lead",a)
s.S(0,"hold")
this.G(a,b)},
bJ(a,b,c){var s=this.a
s.RG.k(0,"hold",a);++s.ay
s.CW=c+b},
gba(){return this.a.RG.h(0,"hold")!=null?B.c:A.X.prototype.gba.call(this)},
ai(a,b,c){var s,r,q=this
if(q.a.RG.h(0,"hold")!=null)return"wrongPhase"
s=q.Y(a,b)
if(s!=null)return s
r=q.aA(a,b.h(0,"c"))
if(r==null||r.length!==1)return"notInHand"
if(!B.a.t(q.bK(a),B.a.gm(r)))return"notPlayable"
q.cp(a,B.a.gm(r),c)
return null},
cp(a,b,c){var s,r,q,p,o,n,m=this,l=m.a,k=l.b
if(!(a>=0&&a<k.length))return A.a(k,a)
s=k[a]
B.a.S(s.c,b)
s.Q=0
s.u("played")
r=t.Y
B.a.k(l.k4,a,A.b([b],r))
l.x=a
q=m.c
B.a.j(q,new A.h("play",a,-1,1,A.b([b],r),null,B.b,B.c))
m.bP(a,b)
p=m.gb9()
o=k.length
if(p.length<o){m.G(B.d.B(a+1,o),c)
return}k=l.RG.h(0,"lead")
if(k==null)k=0
n=B.d.B(k+A.iY(p,m.gaN(),m.gcH()),o)
l.x=l.r=n
B.a.j(q,new A.h("trickWon",n,-1,0,p,null,B.b,B.c))
m.bJ(1,1400,c)},
dJ(a){var s=this,r=s.a,q=r.r,p=s.gb9(),o=r.b,n=B.a.a4(o,new A.hS())
B.a.D(r.d,p)
if(!(q>=0&&q<o.length))return A.a(o,q)
o[q].u("tricks")
B.a.j(s.c,new A.h("collect",q,-1,p.length,B.b,null,B.b,B.c))
s.cP(q,p,n)
if(n){s.b5()
r.RG.S(0,"hold")
s.ci(a)}else s.bO(q,a)},
a5(a){var s,r,q,p,o=this,n=o.a
switch(n.RG.h(0,"hold")){case 1:o.dJ(a)
return
case 2:n.RG.S(0,"hold")
o.aU(a)
return}s=n.r
r=n.b
if(!(s>=0&&s<r.length))return A.a(r,s)
q=r[s].Q
B.a.j(o.c,new A.h("timeout",s,-1,0,B.b,null,B.b,B.c))
p=A.o(o.bK(s),t.U)
B.a.R(p,new A.hT(o))
o.cp(s,B.a.gm(p),a)
if(!(s<r.length))return A.a(r,s)
r[s].Q=q+1},
aH(a,b,c){return"drawDisabled"},
ap(a,b,c){return"cannotPass"}}
A.hS.prototype={
$1(a){return t.k.a(a).c.length===0},
$S:9}
A.hT.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return B.d.H(s.aW(a,s.gaN()),s.aW(b,s.gaN()))},
$S:5}
A.bU.prototype={
aW(a,b){return A.dL(t.U.a(a),A.d(b))},
bK(a){var s=this.a
if(s.RG.h(0,"bid")===0){s=s.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=A.kF(s[a].c,this.gb9(),this.gaN())}else s=B.b
return s},
a9(a,b){var s
t.L.a(a)
s=this.a
s.saE(A.b([0,0],t.t))
s.RG.k(0,"dealer",this.b.A(4))
this.aU(b)},
aU(a){var s,r,q,p,o,n,m,l,k=this,j=k.a,i=j.RG.h(0,"dealer")
i.toString
s=A.iw(j.a)
B.a.a7(s,k.b)
j.saj(s)
s=t.Y
j.saq(A.b([],s))
j.sbc(A.b([0,0],t.t))
for(r=j.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.f)(r),++p)r[p].sak(A.b([],s))
for(o=1;o<=4;++o)for(q=i+o,n=0;n<5;++n){m=B.d.B(q,4)
if(!(m<r.length))return A.a(r,m)
m=r[m].c
l=j.c
if(0>=l.length)return A.a(l,-1)
B.a.j(m,l.pop())}r=j.c
if(0>=r.length)return A.a(r,-1)
j.saw(A.b([A.b([r.pop()],s)],t.u))
s=j.RG
s.k(0,"tr",-1)
s.k(0,"tk",-1)
s.k(0,"bid",1)
s.k(0,"_bel",-1)
s.k(0,"belN",0)
s.k(0,"t0",0)
s.k(0,"t1",0)
s.S(0,"lead")
s.S(0,"hold")
k.b5()
B.a.j(k.c,new A.h("deal",-1,-1,5,B.b,null,B.b,B.c))
k.G(B.d.B(i+1,4),a)},
ao(a,b,c){return J.M(b.h(0,"a"),"bid")?this.c9(a,b,c):this.dv(a,b,c)},
c9(a,b,c){var s,r,q,p,o,n=this,m=null,l=n.a,k=n.Y(a,b)
if(k!=null)return k
s=l.RG.h(0,"bid")
if(s==null)s=0
if(s===0||l.RG.h(0,"hold")!=null)return"wrongPhase"
r=J.ay(B.a.gm(l.e)).f.a
q=b.h(0,"s")
p=l.b
if(!(a>=0&&a<p.length))return A.a(p,a)
p[a].Q=0
if(A.aL(q)&&q>=0&&q<4){p=q===r
if(s===1?!p:p)return"badSuit"
n.ei(a,q,c)
return m}p=n.c
B.a.j(p,new A.h("pass",a,-1,0,B.b,m,B.b,B.c))
o=l.RG.h(0,"dealer")
o.toString
if(a!==o)n.G(B.d.B(a+1,4),c)
else{++o
if(s===1){l.RG.k(0,"bid",2)
n.G(B.d.B(o,4),c)}else{B.a.j(p,new A.h("redeal",-1,-1,0,B.b,m,B.b,B.c))
l.RG.k(0,"dealer",B.d.B(o,4))
n.aU(c)}}return m},
ei(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=J.ay(B.a.gm(h.e)),f=h.RG.h(0,"dealer")
f.toString
h.saw(A.b([],t.u))
s=h.RG
s.k(0,"tr",b)
s.k(0,"tk",a)
s.k(0,"bid",0)
s=h.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
B.a.j(r.c,g)
r.u("takes")
r=t.Y
q=this.c
B.a.j(q,new A.h("trump",a,-1,b,A.b([g],r),null,B.b,B.c))
for(p=t.S,o=1;o<=4;++o){n=B.d.B(f+o,4)
m=A.b([],r)
l=n===a
k=0
for(;;){if(!(k<(l?2:3)))break
j=h.c
if(0>=j.length)return A.a(j,-1)
B.a.j(m,j.pop());++k}if(!(n<s.length))return A.a(s,n)
B.a.D(s[n].c,m)
B.a.j(q,new A.h("draw",n,-1,m.length,B.b,null,m,A.a5([n],p)))}for(n=0;n<4;++n){if(!(n<s.length))return A.a(s,n)
i=s[n].c
if(B.a.E(i,new A.dX(b))&&B.a.E(i,new A.dY(b)))h.RG.k(0,"_bel",n)}this.bO(B.d.B(f+1,4),c)},
bP(a,b){var s,r=this.a,q=!1
if(r.RG.h(0,"_bel")===a)if(b.f.a===this.gaN()){q=b.c
q=q===12||q===13}if(q){q=r.RG.h(0,"belN")
s=(q==null?0:q)+1
r.RG.k(0,"belN",s)
q=s===1?"belote":"rebelote"
B.a.j(this.c,new A.h("event",a,-1,0,B.b,q,B.b,B.c))
if(s===2){q=r.b
if(!(a>=0&&a<q.length))return A.a(q,a)
q[a].u("belotes")}}},
cP(a,b,c){var s,r,q,p,o
t.v.a(b)
s=this.a
r=B.d.B(a,2)
q=s.R8
if(!(r<q.length))return A.a(q,r)
p=q[r]
o=B.a.a_(b,0,new A.dW(this),t.S)
B.a.k(q,r,p+(o+(c?10:0)))
q=s.RG
p="t"+r
o=q.h(0,p)
q.k(0,p,(o==null?0:o)+1)},
ci(a){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.a,e=f.RG.h(0,"tk")
e.toString
s=B.d.B(e,2)
r=1-s
q=A.o(f.R8,t.S)
p=A.b([0,0],t.t)
for(o=[0,1],n=o.length,m=0;m<n;++m){l=o[m]
if(f.RG.h(0,"t"+l)===8)B.a.k(q,l,252)}k=f.RG.h(0,"_bel")
if(k==null)k=-1
if(k>=0&&f.RG.h(0,"belN")===2)B.a.k(p,B.d.B(k,2),20)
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
n[e].u("contracts")}else{if(!(r<i))return A.a(o,r)
n=o[r]
i=f.RG.h(0,"t"+s)===0?252:162
B.a.k(o,r,n+(i+p[r]))
i=f.p4
if(!(s<i.length))return A.a(i,s)
B.a.k(i,s,i[s]+p[s])}if(f.RG.h(0,"t"+s)===8){o=f.b
if(!(e>=0&&e<o.length))return A.a(o,e)
o[e].u("capots")}o=j?1:0
B.a.j(g.c,new A.h("dealEnd",e,-1,o,B.b,null,B.b,B.c))
if(B.a.E(f.p4,new A.dT())){o=f.p4
n=o.length
if(0>=n)return A.a(o,0)
i=o[0]
if(1>=n)return A.a(o,1)
o=o[1]
if(i===o)h=s
else h=i>o?0:1
g.aM(new A.dU(h,e))
return}e=f.RG
o=e.h(0,"dealer")
o.toString
e.k(0,"dealer",B.d.B(o+1,4))
g.bJ(2,2600,a)},
aI(){var s,r,q,p,o,n=this.a,m=n.p4,l=m.length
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
this.aM(new A.dV(l>=o[1]?0:1))},
a5(a){var s,r,q,p=this,o=p.a
if(o.RG.h(0,"hold")==null){s=o.RG.h(0,"bid")
s=(s==null?0:s)>0}else s=!1
if(s){r=o.r
s=o.b
if(!(r>=0&&r<s.length))return A.a(s,r)
q=s[r].Q
B.a.j(p.c,new A.h("timeout",r,-1,0,B.b,null,B.b,B.c))
p.c9(r,B.D,a)
if(!(r<s.length))return A.a(s,r)
s[r].Q=q+1
return}p.dA(a)}}
A.dX.prototype={
$1(a){t.U.a(a)
return a.f.a===this.a&&a.c===13},
$S:0}
A.dY.prototype={
$1(a){t.U.a(a)
return a.f.a===this.a&&a.c===12},
$S:0}
A.dW.prototype={
$2(a,b){return A.d(a)+A.jn(t.U.a(b),this.a.gaN())},
$S:10}
A.dT.prototype={
$1(a){return A.d(a)>=501},
$S:3}
A.dU.prototype={
$1(a){var s=B.d.B(a,2)===this.a?0:10
return s+(a===this.b?0:1)},
$S:2}
A.dV.prototype={
$1(a){return B.d.B(a,2)===this.a?0:1},
$S:2}
A.bX.prototype={
aW(a,b){t.U.a(a)
A.d(b)
return a.c},
bK(a){var s=this.a,r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
return A.kG(r[a].c,this.gb9(),s.RG.h(0,"hb")===1,s.RG.h(0,"first")===1)},
gcB(){var s=this.a,r=s.b.length,q=s.RG.h(0,"deal")
if(q==null)q=1
if(r===4)return B.bm[B.d.B(q,4)]
return B.bl[B.d.B(q,3)]},
a9(a,b){var s
t.L.a(a)
s=this.a
s.saE(A.am(s.b.length,0,!1,t.S))
s.RG.k(0,"deal",0)
this.aU(b)},
aU(a){var s,r,q,p,o,n=this,m=n.a,l=m.b,k=l.length,j=A.iw(m.a)
B.a.a7(j,n.b)
m.saj(j)
j=t.Y
m.saq(A.b([],j))
m.sbc(A.am(k,0,!1,t.S))
for(s=l.length,r=0;r<l.length;l.length===s||(0,A.f)(l),++r)l[r].sak(A.b([],j))
q=m.c
m.saj(A.b([],j))
n.b4(q)
l=m.RG
j=l.h(0,"deal")
l.k(0,"deal",(j==null?0:j)+1)
l.k(0,"hb",0)
l.k(0,"first",1)
l.S(0,"lead")
l.S(0,"hold")
n.b5()
p=n.gcB()
if(p===0)return n.cR(a)
l=A.b([],t.p)
for(j=t.t,o=0;o<k;++o)l.push(A.b([o,B.d.B(o+p+k,k),3],j))
m.sbV(l)
m.Q=B.z
m.CW=a+3e4
B.a.j(n.c,new A.h("passCards",-1,-1,p,B.b,null,B.b,B.c))},
cR(a){var s=B.a.V(this.a.b,new A.eq())
this.bO(s<0?0:s,a)},
bH(a,b,c){var s,r,q,p,o=this.a
if(o.Q!==B.z)return"wrongPhase"
s=B.a.V(o.at,new A.el(a))
if(s<0)return"notYourTurn"
r=b.h(0,"c")
q=this.aA(a,typeof r=="string"?A.b([r],t.s):r)
if(q==null)return"notInHand"
if(q.length!==3)return"giveCount"
p=o.b
if(!(a>=0&&a<p.length))return A.a(p,a)
p[a].Q=0
this.cm(s,q,c)
return null},
cm(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.v.a(b)
s=h.a
r=B.a.T(s.at,a)
q=s.b
if(0>=r.length)return A.a(r,0)
p=r[0]
if(!(p>=0&&p<q.length))return A.a(q,p)
B.a.am(q[p].c,B.a.gac(b))
p=s.k4
if(0>=r.length)return A.a(r,0)
B.a.k(p,r[0],b)
p=A.j(b)
s.ok.D(0,new A.y(b,p.i("c(1)").a(new A.em()),p.i("y<1,c>")))
if(0>=r.length)return A.a(r,0)
p=h.c
B.a.j(p,new A.h("give",r[0],-1,3,B.b,null,B.b,B.c))
if(s.at.length!==0)return
o=q.length
n=h.gcB()
for(m=t.S,l=0;l<o;++l){k=B.d.B(l+n+o,o)
j=s.k4
if(!(l<j.length))return A.a(j,l)
i=j[l]
if(!(k<q.length))return A.a(q,k)
B.a.D(q[k].c,i)
B.a.j(p,new A.h("tribute",l,k,i.length,B.b,null,i,A.a5([l,k],m)))}s.Q=B.h
h.cR(c)},
bD(a){var s,r,q=this.a,p=B.a.gm(q.at)
q=q.b
if(0>=p.length)return A.a(p,0)
s=p[0]
if(!(s>=0&&s<q.length))return A.a(q,s)
r=A.o(q[s].c,t.U)
B.a.R(r,new A.ej())
this.cm(0,A.bE(r,0,A.aY(3,"count",t.S),A.j(r).c).bj(0),a)},
bP(a,b){if(b.f===B.F&&this.a.RG.h(0,"hb")!==1){this.a.RG.k(0,"hb",1)
B.a.j(this.c,new A.h("event",a,-1,0,B.b,"hearts",B.b,B.c))}},
cP(a,b,c){var s,r
t.v.a(b)
s=this.a
r=s.R8
if(!(a>=0&&a<r.length))return A.a(r,a)
B.a.k(r,a,r[a]+B.a.a_(b,0,new A.en(),t.S))
s.RG.k(0,"first",0)
if(B.a.E(b,new A.eo())){r=s.b
if(!(a<r.length))return A.a(r,a)
r[a].u("queens")
B.a.j(this.c,new A.h("event",a,-1,0,B.b,"queen",B.b,B.c))}},
ci(a){var s,r,q,p,o,n=this,m=n.a,l=m.b,k=l.length,j=B.a.O(m.R8,26)
for(s=j<0,r=0;r<k;++r){q=m.p4
if(!(r<q.length))return A.a(q,r)
p=q[r]
if(s){o=m.R8
if(!(r<o.length))return A.a(o,r)
o=o[r]}else o=r===j?0:26
B.a.k(q,r,p+o)}if(j>=0){if(!(j<l.length))return A.a(l,j)
l[j].u("moons")
B.a.j(n.c,new A.h("event",j,-1,0,B.b,"moon",B.b,B.c))}for(r=0;r<k;++r){s=m.R8
if(!(r<s.length))return A.a(s,r)
if(s[r]===0){if(!(r<l.length))return A.a(l,r)
l[r].u("clean")}}B.a.j(n.c,new A.h("dealEnd",-1,-1,j,B.b,null,B.b,B.c))
if(B.a.E(m.p4,new A.eh())){n.aM(new A.ei(m))
return}n.bJ(2,2600,a)},
aI(){return this.aM(new A.ek(this))}}
A.eq.prototype={
$1(a){return B.a.E(t.k.a(a).c,new A.ep())},
$S:9}
A.ep.prototype={
$1(a){t.U.a(a)
return a.f===B.a5&&a.c===2},
$S:0}
A.el.prototype={
$1(a){t.L.a(a)
if(0>=a.length)return A.a(a,0)
return a[0]===this.a},
$S:12}
A.em.prototype={
$1(a){return t.U.a(a).a},
$S:1}
A.ej.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
return B.d.H(A.dM(b)*20+b.c,A.dM(a)*20+a.c)},
$S:5}
A.en.prototype={
$2(a,b){return A.d(a)+A.dM(t.U.a(b))},
$S:10}
A.eo.prototype={
$1(a){t.U.a(a)
return a.f===B.G&&a.c===12},
$S:0}
A.eh.prototype={
$1(a){return A.d(a)>=100},
$S:3}
A.ei.prototype={
$1(a){var s=this.a.p4
if(!(a>=0&&a<s.length))return A.a(s,a)
return s[a]},
$S:2}
A.ek.prototype={
$1(a){var s=this.a.a,r=s.p4
if(!(a>=0&&a<r.length))return A.a(r,a)
r=r[a]
s=s.R8
if(!(a<s.length))return A.a(s,a)
return r+s[a]},
$S:2}
A.dj.prototype={
a9(a,b){var s,r,q,p,o,n=this
t.L.a(a)
s=n.a
r=s.b
q=r.length
n.b4(s.c)
if(s.a.fx&&a.length===q){r=B.a.gm(a)
p=B.a.gI(a)
o=q>=4
n.cT(r,p,o?2:1)
if(o){r=a.length
if(1>=r)return A.a(a,1)
p=a[1]
o=q-2
if(!(o<r))return A.a(a,o)
n.cT(p,a[o],1)}s.r=B.a.gI(a)
s.Q=B.z
s.CW=b+25e3
return}r=B.a.V(r,new A.hb())
s.r=r
n.G(r,b)},
cT(a,b,c){var s,r,q,p,o=this.a,n=o.b
if(!(b>=0&&b<n.length))return A.a(n,b)
s=n[b].c
B.a.R(s,new A.hc(this))
r=B.a.du(s,s.length-c)
q=s.length
p=q-c
s.$flags&1&&A.W(s,18)
A.je(p,q,q)
s.splice(p,q-p)
if(!(a>=0&&a<n.length))return A.a(n,a)
B.a.D(n[a].c,r)
B.a.j(o.at,A.b([a,b,c],t.t))
B.a.j(this.c,new A.h("tribute",b,a,c,B.b,null,r,A.a5([b,a],t.S)))},
bH(a,b,c){var s,r,q,p,o,n=this.a
if(n.Q!==B.z)return"wrongPhase"
s=B.a.V(n.at,new A.h8(a))
if(s<0)return"notYourTurn"
r=b.h(0,"c")
q=this.aA(a,typeof r=="string"?A.b([r],t.s):r)
if(q==null)return"notInHand"
p=q.length
o=n.at
if(!(s<o.length))return A.a(o,s)
o=o[s]
if(2>=o.length)return A.a(o,2)
if(p!==o[2])return"giveCount"
this.cL(s,q,c)
return null},
cL(a,b,c){var s,r,q,p
t.v.a(b)
s=this.a
r=B.a.T(s.at,a)
q=s.b
if(0>=r.length)return A.a(r,0)
p=r[0]
if(!(p>=0&&p<q.length))return A.a(q,p)
B.a.am(q[p].c,B.a.gac(b))
if(1>=r.length)return A.a(r,1)
p=r[1]
if(!(p>=0&&p<q.length))return A.a(q,p)
B.a.D(q[p].c,b)
p=r.length
if(0>=p)return A.a(r,0)
q=r[0]
if(1>=p)return A.a(r,1)
p=r[1]
B.a.j(this.c,new A.h("tribute",q,p,b.length,B.b,null,b,A.a5([q,p],t.S)))
if(s.at.length===0)this.G(s.r,c)},
bD(a){var s,r,q=this.a,p=B.a.gm(q.at)
q=q.b
if(0>=p.length)return A.a(p,0)
s=p[0]
if(!(s>=0&&s<q.length))return A.a(q,s)
r=A.o(q[s].c,t.U)
B.a.R(r,new A.h7(this))
if(2>=p.length)return A.a(p,2)
this.cL(0,A.bE(r,0,A.aY(p[2],"count",t.S),A.j(r).c).bj(0),a)},
ai(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.Y(a,b)
if(g!=null)return g
s=h.a
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
q=r[a]
p=h.aA(a,b.h(0,"c"))
if(p==null)return"notInHand"
o=A.bQ(s.a0(),p)
if(o!=null)return o
n=B.a.gm(p).c
r=s.a0().a8(n)
m=s.e
l=m.length!==0&&J.ay(B.a.gI(m)).c===n
h.by(a,p)
B.a.j(s.e,p)
s.x=a
m=s.a
if(!m.ay)s.sag(A.C(t.S))
k=h.c
B.a.j(k,new A.h("play",a,-1,p.length,p,null,B.b,B.c))
if(p.length===4&&m.p2.t(0,B.Z)){s.cy=s.ay<s.cy?0:1073741824
q.u("revolutions")
B.a.j(k,new A.h("event",a,-1,0,B.b,"revolution",B.b,B.c))}if(q.c.length===0){if(n===2&&m.p2.t(0,B.P))h.bE(a,"two")
else h.ab(a)
if(h.aL())return null}for(k=s.e,j=A.j(k).i("bg<1>"),j=new A.bg(k,j).dw(0,j.i("k(K.E)").a(new A.h9(n))),j=new A.bh(J.ah(j.a),j.b,j.$ti.i("bh<1>")),i=0;j.n();)i+=j.gq().length
if(!(r===15&&m.p2.t(0,B.a_)))r=i===4&&p.length<4
else r=!0
if(r)h.aY(c)
else h.cw(c,l&&m.p2.t(0,B.a0))
return null},
aY(a){var s,r,q=this,p=q.a,o=p.x
q.bw()
s=p.b
if(!(o>=0&&o<s.length))return A.a(s,o)
s=s[o]
r=s.d===0&&s.e===0?o:q.J(o)
B.a.j(q.c,new A.h("pileWon",o,r,0,B.b,null,B.b,B.c))
q.G(r,a)},
cw(a,b){var s,r,q,p,o=this,n=o.a,m=A.b([],t.t)
for(s=o.aB(o.J(n.r)),r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q){p=s[q]
if(p!==n.x&&!n.y.t(0,p))m.push(p)}if(b&&m.length!==0)B.a.j(o.c,new A.h("blocked",n.r,B.a.T(m,0),0,B.b,null,B.b,B.c))
if(m.length===0)o.aY(a)
else o.G(B.a.gm(m),a)},
e0(a){return this.cw(a,!1)},
ap(a,b,c){var s,r,q=this,p=q.Y(a,b)
if(p!=null)return p
s=q.a
if(s.e.length===0)return"mustLead"
r=s.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
s.y.j(0,a)
B.a.j(q.c,new A.h("pass",a,-1,0,B.b,null,B.b,B.c))
q.e0(c)
return null},
aH(a,b,c){return"drawDisabled"},
a5(a){var s,r,q,p=this,o=p.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(p.c,new A.h("timeout",n,-1,0,B.b,null,B.b,B.c))
if(p.ap(n,B.D,a)!=null){r=o.a0()
if(!(n<m.length))return A.a(m,n)
q=t.z
p.ai(n,A.q(["c",A.b([B.a.a6(m[n].c,new A.hd(r)).gF()],t.s)],q,q),a)}if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1}}
A.hb.prototype={
$1(a){return B.a.E(t.k.a(a).c,new A.ha())},
$S:9}
A.ha.prototype={
$1(a){t.U.a(a)
return a.f===B.F&&a.c===12},
$S:0}
A.hc.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=a.c
if(r===2)r=15
s=b.c
return B.d.H(r,s===2?15:s)},
$S:5}
A.h8.prototype={
$1(a){t.L.a(a)
if(0>=a.length)return A.a(a,0)
return a[0]===this.a},
$S:12}
A.h7.prototype={
$2(a,b){var s,r=t.U
r.a(a)
r.a(b)
r=a.c
if(r===2)r=15
s=b.c
return B.d.H(r,s===2?15:s)},
$S:5}
A.h9.prototype={
$1(a){return J.ay(t.v.a(a)).c===this.a},
$S:7}
A.hd.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return s.a8(b.c)<s.a8(a.c)?b:a},
$S:8}
A.dl.prototype={
a9(a,b){var s,r,q,p,o
t.L.a(a)
s=this.a
r=A.b([],t.p)
for(q=t.S,p=0;p<6;++p)r.push(A.am(7,0,!1,q))
s.sbe(r)
o=a.length===2?B.a.gI(a):this.b.A(2)
s.RG.k(0,"st",o)
this.G(o,b)},
ao(a,b,c){var s,r,q=this.Y(a,b)
if(q!=null)return q
if(!J.M(b.h(0,"a"),"drop"))return"unknownAction"
s=b.h(0,"k")
if(!A.aL(s))return"badTarget"
r=this.a
if(A.bS(r.p2,s)<0)return"columnFull"
r=r.b
if(!(a>=0&&a<r.length))return A.a(r,a)
r[a].Q=0
this.cg(a,s,c)
return null},
cg(a,b,c){var s,r,q,p,o,n=this,m=n.a,l=A.bS(m.p2,b),k=m.p2
if(!(l>=0&&l<k.length))return A.a(k,l)
J.j0(k[l],b,a+1)
m.x=a
k=m.b
if(!(a>=0&&a<k.length))return A.a(k,a)
k[a].u("played")
s=n.c
B.a.j(s,new A.h("drop",a,l,b,B.b,null,B.b,B.c))
r=A.jw(m.p2,l,b)
if(r.length!==0){for(q=0;q<r.length;++q){p=m.RG
o=r[q]
p.k(0,"ln"+q,o.a*7+o.b)}if(!(a<k.length))return A.a(k,a)
k[a].u("fours")
B.a.j(s,new A.h("line",a,-1,r.length,B.b,null,B.b,B.c))
n.bz(a)
return}if(J.j2(B.a.gm(m.p2),new A.he())){B.a.j(s,new A.h("event",-1,-1,0,B.b,"full",B.b,B.c))
k=m.RG.h(0,"st")
n.bz(1-(k==null?0:k))
return}n.G(1-a,c)},
bz(a){this.ab(a)
this.ab(1-a)
this.b2()},
aI(){var s=this.a.RG.h(0,"st")
return this.bz(1-(s==null?0:s))},
a5(a){var s,r,q,p,o=this.a,n=o.r,m=o.b
if(!(n>=0&&n<m.length))return A.a(m,n)
s=m[n].Q
B.a.j(this.c,new A.h("timeout",n,-1,0,B.b,null,B.b,B.c))
r=A.b([],t.t)
for(q=0;q<7;++q){p=B.a4[q]
if(A.bS(o.p2,p)>=0)r.push(p)}this.cg(n,B.a.gm(r),a)
if(!(n<m.length))return A.a(m,n)
m[n].Q=s+1},
aH(a,b,c){return"drawDisabled"},
ap(a,b,c){return"cannotPass"}}
A.he.prototype={
$1(a){return A.d(a)!==0},
$S:3}
A.ch.prototype={
a9(a,b){var s,r,q,p,o,n,m,l=this
t.L.a(a)
s=l.a
for(r=s.b,q=0;q<13;++q)for(p=r.length,o=0;o<r.length;r.length===p||(0,A.f)(r),++o){n=r[o].c
m=s.c
if(0>=m.length)return A.a(m,-1)
B.a.j(n,m.pop())}p=s.c
if(0>=p.length)return A.a(p,-1)
s.saq(A.b([p.pop()],t.Y))
B.a.j(l.c,new A.h("deal",-1,-1,13,B.b,null,B.b,B.c))
l.aa(l.b.A(r.length),b)},
aa(a,b){var s=this.a,r=s.RG
r.S(0,"dr")
r.S(0,"tk")
this.G(a,b)
s.CW=b+s.a.d*1000},
dT(){var s,r,q=this.a
if(q.c.length===0){s=q.d
if(s.length<2)return null
r=s.pop()
s=q.d
B.a.a7(s,this.b)
q.saj(s)
q.saq(A.b([r],t.Y))
B.a.j(this.c,new A.h("reshuffle",-1,-1,q.c.length,B.b,null,B.b,B.c))}s=q.c
if(0>=s.length)return A.a(s,-1)
return s.pop()},
ao(a,b,c){var s,r=this,q=r.Y(a,b)
if(q!=null)return q
switch(b.h(0,"a")){case"draw":s=r.bR(a,!1,c)
break
case"take":s=r.bR(a,!0,c)
break
case"meld":s=r.e_(a,b.h(0,"m"),c)
break
case"add":s=r.dP(a,b.h(0,"k"),b.h(0,"c"),c)
break
case"play":s=r.cd(a,b.h(0,"c"),c)
break
default:s="unknownAction"
break}return s},
bR(a,b,c){var s,r,q,p=null,o=this.a
if(o.RG.h(0,"dr")===1)return"alreadyDrew"
if(b){s=o.d
r=s.length
if(r===0)q=p
else{if(0>=r)return A.a(s,-1)
s=s.pop()
q=s}}else q=this.dT()
if(q==null)return"emptyDraw"
s=o.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
B.a.j(s.c,q)
s.Q=0
s.u("drawn")
s=q.a
r=t.S
o.sar(A.a5([s],r))
o.RG.k(0,"dr",1)
if(b)o.RG.k(0,"tk",s)
s=t.Y
s=b?new A.h("pickDiscard",a,-1,0,A.b([q],s),p,B.b,B.c):new A.h("draw",a,-1,1,B.b,p,A.b([q],s),A.a5([a],r))
B.a.j(this.c,s)
return p},
e_(a,b,c){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.a,g=h.b
if(!(a>=0&&a<g.length))return A.a(g,a)
s=g[a]
if(h.RG.h(0,"dr")!==1)return"mustDraw"
if(!t.j.b(b)||J.aN(b)||b.length>6)return"badMeld"
r=A.b([],t.u)
g=t.S
q=A.C(g)
for(p=b.length,o=0;o<b.length;b.length===p||(0,A.f)(b),++o){n=i.cD(a,b[o])
if(n==null||B.a.E(n,new A.hg(q)))return"notInHand"
m=A.bP(n)
if(m==null)return"badMeld"
B.a.j(r,m)}p="o"+a
if(h.RG.h(0,p)!==1&&B.a.a_(r,0,new A.hh(),g)<51)return"openTooLow"
l=h.RG.h(0,p)!==1
B.a.am(s.c,new A.hi(q))
o=s.Q=0
s.aP("melds",r.length)
B.a.D(h.e,r)
h.RG.k(0,p,1)
g=r.length
p=l?"open":null
k=A.b([],t.Y)
for(j=r.length;o<r.length;r.length===j||(0,A.f)(r),++o)B.a.D(k,r[o])
B.a.j(i.c,new A.h("meld",a,-1,g,k,p,B.b,B.c))
i.ct(a,c,l)
return null},
dP(a,b,c,d){var s,r,q,p=this,o=p.a,n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
s=n[a]
if(o.RG.h(0,"dr")!==1)return"mustDraw"
if(o.RG.h(0,"o"+a)!==1)return"notOpened"
if(!A.aL(b)||b<0||b>=o.e.length)return"badTarget"
r=p.cD(a,c)
if(r==null)return"notInHand"
n=o.e
if(b>>>0!==b||b>=n.length)return A.a(n,b)
n=A.o(n[b],t.U)
B.a.D(n,r)
q=A.bP(n)
if(q==null)return"badMeld"
B.a.am(s.c,B.a.gac(r))
s.Q=0
s.aP("layoffs",r.length)
B.a.k(o.e,b,q)
B.a.j(p.c,new A.h("layoff",a,b,r.length,r,null,B.b,B.c))
p.cs(a,d)
return null},
cd(a,b,c){var s,r,q,p=this,o=p.a,n=o.b
if(!(a>=0&&a<n.length))return A.a(n,a)
s=n[a]
if(o.RG.h(0,"dr")!==1)return"mustDraw"
r=p.aA(a,b)
if(r==null||r.length!==1)return"notInHand"
q=B.a.gm(r)
if(q.a===o.RG.h(0,"tk")&&s.c.length>1)return"sameCard"
B.a.S(s.c,q)
s.Q=0
s.u("played")
B.a.j(o.d,q)
B.a.j(p.c,new A.h("play",a,-1,1,A.b([q],t.Y),null,B.b,B.c))
if(p.cs(a,c))return null
p.aa(B.d.B(a+1,n.length),c)
return null},
cD(a,b){var s,r,q,p,o
if(t.j.b(b)){s=J.a8(b)
s=s.gC(b)||b.length>14||s.an(b).a!==b.length}else s=!0
if(s)return null
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a].c
q=A.b([],t.Y)
for(s=b.length,p=0;p<b.length;b.length===s||(0,A.f)(b),++p){o=B.a.V(r,new A.hk(b[p]))
if(o<0)return null
if(!(o<r.length))return A.a(r,o)
B.a.j(q,r[o])}return q},
bQ(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
return B.a.a_(s[a].c,0,new A.hj(),t.S)},
ct(a,b,c){var s,r,q=this,p=q.a,o=p.b
if(!(a>=0&&a<o.length))return A.a(o,a)
s=o[a]
if(s.c.length!==0)return!1
s.u("outs")
if(c){if(!(a<o.length))return A.a(o,a)
o[a].u("ramis")
B.a.j(q.c,new A.h("event",a,-1,0,B.b,"rami",B.b,B.c))}s=A.b([],t.t)
for(r=0;r<o.length;++r)s.push(q.bQ(r))
p.saE(s)
q.aM(new A.hf(a,p))
return!0},
cs(a,b){return this.ct(a,b,!1)},
aI(){var s,r,q=this,p=q.a,o=A.b([],t.t)
for(s=p.b,r=0;r<s.length;++r)o.push(q.bQ(r))
p.saE(o)
q.aM(q.ge2())},
a5(a){var s,r,q,p,o,n,m=this,l=m.a,k=l.r,j=l.b
if(!(k>=0&&k<j.length))return A.a(j,k)
s=j[k]
j=s.Q
B.a.j(m.c,new A.h("timeout",k,-1,0,B.b,null,B.b,B.c))
if(l.RG.h(0,"dr")!==1)m.bR(k,!1,a)
r=s.c
q=A.j(r)
p=q.i("n<1>")
o=A.o(new A.n(r,q.i("k(1)").a(new A.hl(l)),p),p.i("e.E"))
n=o.length===0?s.c:o
m.cd(k,A.b([B.a.a6(n,new A.hm()).gF()],t.s),a)
s.Q=j+1}}
A.hg.prototype={
$1(a){return!this.a.j(0,t.U.a(a).a)},
$S:0}
A.hh.prototype={
$2(a,b){return A.d(a)+A.iU(t.v.a(b))},
$S:25}
A.hi.prototype={
$1(a){return this.a.t(0,t.U.a(a).a)},
$S:0}
A.hk.prototype={
$1(a){return t.U.a(a).gF()===this.a},
$S:0}
A.hj.prototype={
$2(a,b){A.d(a)
t.U.a(b)
return a+(b.f!=null&&b.c===0?25:A.dO(b.c))},
$S:10}
A.hf.prototype={
$1(a){var s
if(a===this.a)s=-1
else{s=this.b.p4
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]}return s},
$S:2}
A.hl.prototype={
$1(a){var s
t.U.a(a)
if(a.a!==this.a.RG.h(0,"tk"))s=!(a.f!=null&&a.c===0)
else s=!1
return s},
$S:0}
A.hm.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=b.f!=null&&b.c===0?25:A.dO(b.c)
return s>(a.f!=null&&a.c===0?25:A.dO(a.c))?b:a},
$S:8}
A.cn.prototype={
ab(a){var s
A.d(a)
s=this.a
B.a.j(s.fx,a)
this.cG(a,s.fx.length)},
bE(a,b){var s=this.a
B.a.j(s.fy,a)
B.a.j(this.c,new A.h("fall",a,-1,0,B.b,b,B.b,B.c))
this.cG(a,s.b.length-s.fy.length+1)},
cG(a,b){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a]
s.d=b
s.y=0
B.a.j(this.c,new A.h("finish",a,-1,b,B.b,null,B.b,B.c))},
aL(){var s=this.a.gN(),r=A.o(s,s.$ti.i("e.E"))
s=r.length
if(s>1)return!1
if(s===1)this.ab(B.a.gm(r))
this.b2()
return!0},
b2(){var s=this.a,r=t.S,q=A.o(s.fx,r),p=s.fy
B.a.D(q,new A.bg(p,A.j(p).i("bg<1>")))
s.sbh(q)
s.k1=s.id=0
s.sb0(A.C(r))
this.bA()},
b8(a){var s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
s=s[a].c
return s.length*1000+B.a.a_(s,0,new A.hR(),t.S)},
aI(){var s=this,r=s.aB(s.a.r),q=A.o(r,t.S)
B.a.R(q,new A.hO(s,r))
B.a.U(q,s.gcY())
s.b2()},
aM(a){var s,r,q
t.dF.a(a)
s=this.a.b.length
r=J.j7(s,t.S)
for(q=0;q<s;++q)r[q]=q
B.a.R(r,new A.hQ(a))
B.a.U(r,this.gcY())
this.b2()},
b4(a){var s,r,q,p,o,n
t.v.a(a)
s=this.a.b
r=s.length
q=B.m.es(a.length/r)
p=this.b.A(r)
for(o=0;a.length!==0;++o){n=B.d.B(p+o,r)
if(!(n<s.length))return A.a(s,n)
B.a.j(s[n].c,B.a.eR(a))}B.a.j(this.c,new A.h("deal",-1,-1,q,B.b,null,B.b,B.c))},
aA(a,b){var s,r,q,p,o,n,m
if(t.j.b(b)){s=J.a8(b)
s=s.gC(b)||b.length>8||s.an(b).a!==b.length}else s=!0
if(s)return null
r=A.b([],t.Y)
for(s=b.length,q=this.a.b,p=0;p<b.length;b.length===s||(0,A.f)(b),++p){o=b[p]
if(!(a>=0&&a<q.length))return A.a(q,a)
n=B.a.V(q[a].c,new A.hP(o))
if(n<0)return null
if(!(a<q.length))return A.a(q,a)
m=q[a].c
if(!(n<m.length))return A.a(m,n)
B.a.j(r,m[n])}return r},
by(a,b){var s,r
t.v.a(b)
s=this.a.b
if(!(a>=0&&a<s.length))return A.a(s,a)
r=s[a]
B.a.am(r.c,B.a.gac(b))
r.Q=0
r.aP("played",b.length)
if(b.length>1){if(!(a<s.length))return A.a(s,a)
s[a].u("combos")}if(b.length===4){if(!(a<s.length))return A.a(s,a)
s[a].u("quads")}}}
A.hR.prototype={
$2(a,b){return A.d(a)+t.U.a(b).gbm()},
$S:10}
A.hO.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=B.d.H(s.b8(a),s.b8(b))
if(r!==0)s=r
else{s=this.b
s=B.d.H(B.a.O(s,a),B.a.O(s,b))}return s},
$S:4}
A.hQ.prototype={
$2(a,b){var s,r
A.d(a)
A.d(b)
s=this.a
r=J.ax(s.$1(a),s.$1(b))
return r!==0?r:B.d.H(a,b)},
$S:4}
A.hP.prototype={
$1(a){return t.U.a(a).gF()===this.a},
$S:0}
A.fc.prototype={
dB(a,b){var s,r,q,p,o,n=this,m=new A.fd(),l=new A.fg(b)
if(6>=a.length)return A.a(a,6)
s=a[6]
r=t.f
if(s!=null)m=A.lW(r.a(s),m,A.u(a[0]),l)
else{s=A.u(a[0])
q=A.u(a[1])
r=A.dp(r.a(a[2]))
p=a.length
if(3>=p)return A.a(a,3)
o=A.U(a[3])
if(4>=p)return A.a(a,4)
l=A.k3(m,q,r,12e3,s,o,A.U(a[4]),null,15e3,l)
m=l}n.a!==$&&A.nJ()
n.a=m
if(5>=a.length)return A.a(a,5)
if(A.U(a[5]))m.seN(new A.fe(n,b))
A.m_(B.aX,new A.ff(n))},
eH(a){var s,r,q=a.length
if(0>=q)return A.a(a,0)
switch(a[0]){case"r":s=this.a
s===$&&A.dP()
if(1>=q)return A.a(a,1)
r=A.u(a[1])
if(2>=q)return A.a(a,2)
s.eQ(r,t.f.a(a[2]))
break
case"c":s=this.a
s===$&&A.dP()
if(1>=q)return A.a(a,1)
r=A.u(a[1])
if(2>=q)return A.a(a,2)
s.c2(r,A.U(a[2]))
break
case"a":q=this.a
q===$&&A.dP()
q.Z()
q.cE()
break}}}
A.fd.prototype={
$0(){return Date.now()},
$S:39}
A.fg.prototype={
$3(a,b,c){return this.a.$1(["s",a,b,t.x.a(c)])},
$S:40}
A.fe.prototype={
$0(){var s=this.a.a
s===$&&A.dP()
return this.b.$1(["p",s.dm()])},
$S:13}
A.ff.prototype={
$1(a){var s=this.a.a
s===$&&A.dP()
return s.eW()},
$S:41}
A.dn.prototype={}
A.aT.prototype={
a3(){return"RoomStatus."+this.b}}
A.aj.prototype={
W(){var s=this
return A.q(["id",s.a,"n",s.b,"bot",s.c,"av",s.d,"fr",s.e,"ti",s.f,"bk",s.r,"lv",s.w,"rt",s.x,"gm",s.y,"on",s.z,"sp",s.Q,"lf",s.as,"au",s.ax,"rd",s.at,"aw",s.ay],t.N,t.z)},
seo(a){this.d=A.u(a)},
seF(a){this.e=A.u(a)},
seX(a){this.f=A.u(a)},
sep(a){this.r=A.u(a)},
seL(a){this.ch=A.d(a)}}
A.hn.prototype={
gah(){var s=this.Q,r=A.j(s)
return new A.n(s,r.i("k(1)").a(new A.hz()),r.i("n<1>"))},
af(a){var s,r,q,p
for(s=this.Q,r=s.length,q=0;q<r;++q){p=s[q]
if(p.a===a)return p}return null},
eQ(a,b){var s,r,q,p,o=this,n=b.h(0,"id")
if(typeof n=="string"){r=o.fr
q=r.h(0,a)
if(q==null){q=A.b([],t.s)
r.k(0,a,q)}if(B.a.t(q,n))return
B.a.j(q,n)
if(q.length>64)B.a.T(q,0)}s=null
try{s=o.dV(a,b)}catch(p){s="malformed"}if(s!=null)o.d.$3(a,"err",A.q(["id",n,"code",s,"at",++o.cx],t.N,t.z))},
dV(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e="badTarget",d=b.h(0,"t"),c=J.aZ(d)
if(c.a1(d,"hello"))return g.dW(a,b)
s=g.af(a)
if(s==null||s.as)return"notMember"
r=a===g.a
if(s.ax&&c.a1(d,"act"))s.ax=!1
if("act"===d)return g.ed(a,t.f.a(b.h(0,"a")))
if("sync"===d){g.c2(a,!0)
g.b6(a)
return f}if("chat"===d)return g.ee(s,A.u(b.h(0,"m")))
if("quick"===d)return g.cO(s,f,A.u(b.h(0,"k")))
if("emote"===d){if(!g.cr(a))return"slowDown"
c=g.dx
B.a.j(c,[++g.dy,a,B.e.a2(A.w(b.h(0,"e")),0,Math.min(12,A.w(b.h(0,"e")).length))])
if(c.length>6)B.a.T(c,0)
g.aT("emote",A.q(["l",c],t.N,t.z))
return f}if("away"===d){s.ay=J.M(b.h(0,"v"),!0)
g.Z()
return f}if("ready"===d){s.at=!0
g.Z()
if(g.as===B.k){c=g.gah()
q=c.$ti
q=new A.n(c,q.i("k(e.E)").a(new A.hs()),q.i("n<e.E>")).a4(0,new A.ht())
c=q}else c=!1
if(c){c=g.id
q=g.e.$0()
if(typeof q!=="number")return q.f2()
g.id=Math.min(c,q+600)}return f}if("leave"===d){g.cq(s)
return f}p="cfg"===d
if(p&&r){if(g.as===B.k)return"inGame"
o=A.dp(t.f.a(b.h(0,"cfg")))
n=o.c1()
if(n.length!==0)return"config."+B.a.gm(n)
if(g.gah().gl(0)>o.b)return"config.tooManyPlayers"
g.c=o
g.Z()
return f}m="bot"===d
if(m&&r)return g.c6(A.dK(b.h(0,"lv")))
l="kick"===d
if(l&&r){k=g.af(A.w(b.h(0,"who")))
if(k==null||k.a===g.a)return e
if(!k.c)g.ch.j(0,k.a)
g.d.$3(k.a,"bye",A.q(["why","kicked"],t.N,t.z))
g.cq(k)
return f}j="host"===d
if(j&&r){k=g.af(A.w(b.h(0,"who")))
if(k==null||k.c||!k.z||k.as)return e
g.a=k.a
g.Z()
return f}i="start"===d
if(i&&r)return g.dq()
h="lobby"===d
if(h&&r){if(g.as!==B.M)return"inGame"
g.cV()
return f}c=!0
if(!p)if(!m)if(!l)if(!j)if(!i)c=h
if(c)return"hostOnly"
return"unknownAction"},
dW(a,b){var s,r,q,p,o,n=this
if(n.ch.t(0,a))return"banned"
if(!J.M(b.h(0,"v"),3))return"version"
s=n.af(a)
r=s!=null
if(!r||s.as){if(!(r&&n.as===B.k&&n.at.a.O(0,a)>=0)){if(r)B.a.S(n.Q,s)
q=n.as===B.k||n.gah().gl(0)>=n.c.b
if(q&&!n.c.p1)return n.as===B.k?"inGame":"full"
if(q){r=n.Q
p=A.j(r)
p=new A.n(r,p.i("k(1)").a(new A.hu()),p.i("n<1>")).gl(0)>=8
r=p}else r=!1
if(r)return"full"
s=new A.aj(a,"Joueur",!1)
s.Q=q
B.a.j(n.Q,s)}s.as=!1}r=b.h(0,"n")
o=B.e.dg(A.w(r==null?"":r))
r=new A.hv()
p=o.length
s.b=p===0?"Joueur":B.e.a2(o,0,Math.min(16,p))
s.seo(r.$2(b.h(0,"av"),"fox"))
s.seF(r.$2(b.h(0,"fr"),"plain"))
s.seX(r.$2(b.h(0,"ti"),"rookie"))
s.sep(r.$2(b.h(0,"bk"),"classic"))
r=A.a9(b.h(0,"lv"))
s.w=B.d.bU(r==null?1:r,1,999)
r=A.a9(b.h(0,"rt"))
s.x=B.d.bU(r==null?1000:r,0,5000)
r=A.a9(b.h(0,"gm"))
s.y=B.d.bU(r==null?0:r,0,1e5)
s.z=!0
s.ax=!1
n.Z()
n.b6(a)
return null},
c6(a){var s,r,q,p,o,n,m,l,k=this
if(!k.c.k4)return"botsDisabled"
if(k.as===B.k)return"inGame"
if(k.gah().gl(0)>=k.c.b)return"full"
s=k.Q
r=A.j(s)
q=r.i("m(1)")
r=r.i("y<1,m>")
p=t.bB
o=t.cc
n=o.i("e.E")
m=A.o(new A.n(B.bo,p.a(new A.ho(new A.y(s,q.a(new A.hp()),r).an(0))),o),n)
l=A.o(new A.n(B.aq,p.a(new A.hq(new A.y(s,q.a(new A.hr()),r).an(0))),o),n)
r=++k.k1
q=k.f
p=q.A(m.length)
if(!(p>=0&&p<m.length))return A.a(m,p)
p=new A.aj("bot-"+r,m[p],!0)
r=l.length
o=r===0
n=o?B.aq:l
r=q.A(o?11:r)
if(!(r>=0&&r<n.length))return A.a(n,r)
p.d=n[r]
p.w=1+q.A(40)
p.at=!0
B.a.j(s,p)
k.Z()
return null},
dq(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.as
if(h===B.k)return"inGame"
if(h===B.M)i.cV()
s=i.gah().gl(0)
h=i.c
r=h.a===B.Y||h.id||s<h.gc_()?h.b:s
if(s<r&&h.k4){while(i.gah().gl(0)<r){q=i.c6(null)
if(q!=null)return q}s=i.gah().gl(0)}h=i.c
if(s<h.gc_())return"needPlayers"
p=h.d2(s).c1()
if(p.length!==0)return"config."+B.a.gm(p)
o=i.e.$0()
h=i.c
n=A.b([],t.s)
for(m=i.gah(),l=J.ah(m.a),m=new A.Z(l,m.b,m.$ti.i("Z<1>"));m.n();)n.push(l.gq().a)
i.at=A.lt(h,n,i.f,o)
for(h=i.Q,n=h.length,k=0;k<n;++k){j=h[k]
j.at=j.c}i.as=B.k
i.ax=i.b+"-"+A.w(o)
i.ay=o
B.a.aC(i.CW)
i.fy.aC(0)
B.a.aC(i.go)
i.Z()
i.aJ()
return null},
cV(){var s,r,q,p,o=this
o.as=B.a6
o.at=null
s=o.Q
B.a.am(s,new A.hy())
for(r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q){p=s[q]
p.at=p.c
p.ax=!1
if(p.Q&&o.gah().gl(0)<o.c.b)p.Q=!1}o.Z()},
ed(a,b){var s,r=this,q=r.at
if(q==null||r.as!==B.k)return"noGame"
if(q.a.O(0,a)<0)return"spectator"
s=q.aO(a,b,r.e.$0())
if(s==null)r.aJ()
return s},
cq(a){var s,r,q,p=this
if(p.as===B.k&&!a.Q){a.as=!0
a.z=!1
a.ax=!0}else B.a.S(p.Q,a)
if(a.a===p.a){s=p.Q
r=A.j(s)
q=A.d0(new A.n(s,r.i("k(1)").a(new A.hw()),r.i("n<1>")),t.G)
if(q!=null)p.a=q.a}p.Z()},
c2(a,b){var s=this,r=s.af(a)
if(r==null||r.c||r.as||r.z===b)return
r.z=b
if(b){r.ax=!1
s.b6(a)}else r.seL(s.e.$0())
s.Z()},
cr(a){var s=this.e.$0(),r=this.fx,q=r.h(0,a)
if(q==null){q=A.b([],t.t)
r.k(0,a,q)}B.a.am(q,new A.hx(s))
if(q.length>=5)return!1
B.a.j(q,s)
return!0},
cO(a,b,c){var s,r,q,p,o,n,m=this,l=a.a
if(!m.cr(l))return"slowDown"
s=b==null?"":b
r=A.k2("[\\x00-\\x1f]",!0,!1)
q=B.e.dg(A.nG(s,r," "))
s=c==null
if(s&&q.length===0)return"empty"
if(q.length>160)q=B.e.a2(q,0,160)
r=m.cy
p=t.N
o=t.z
n=A.z(p,o)
n.k(0,"s",++m.db)
n.k(0,"f",l)
n.k(0,"n",a.b)
if(!s)n.k(0,"k",B.e.a2(c,0,Math.min(12,c.length)))
else n.k(0,"m",A.nz(q))
B.a.j(r,n)
if(r.length>40)B.a.T(r,0)
m.aT("chat",A.q(["l",r],p,o))
return null},
ee(a,b){return this.cO(a,b,null)},
eW(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.e.$0(),b=d.at
if(d.as!==B.k||b==null)return
for(s=d.Q,r=s.length,q=d.x,p=0;o=s.length,p<o;s.length===r||(0,A.f)(s),++p){n=s[p]
if(!n.c&&!n.z&&!n.ax&&!n.Q&&c-n.ch>=q){n.ax=!0
d.aT("lobby",d.bZ())
o=d.z
if(o!=null)o.$0()}}m=b.a
if(m.Q===B.E){if(c>=d.id){for(p=0;p<o;++p){n=s[p]
n.at=n.c}b.c4(c)
d.Z()
d.aJ()}return}if(b.df(c)){for(s=m.b,r=s.length,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){l=s[p]
n=d.af(l.a)
if(n!=null&&!n.c&&!n.ax&&l.Q>=2){n.ax=!0
d.aT("lobby",d.bZ())
q=d.z
if(q!=null)q.$0()}}d.aJ()
return}for(s=d.go,r=s.length,k=0;k<r;++k){j=s[k]
i=j.b
h=j.c
if(c<j.a)continue
B.a.T(s,k)
if(b.aO(i,h,c)==null)d.aJ()
return}for(s=b.gba(),s=s.gv(s),r=m.b;s.n();){q=s.gq()
if(q>>>0!==q||q>=r.length)return A.a(r,q)
q=r[q].a
n=d.af(q)
if(n!=null)o=!(n.c||n.ax)
else o=!0
if(o)continue
g=q+"/"+m.ch
s=n.c?d.c.ok:B.ab
f=new A.cQ(s,d.f)
s=d.fy
e=s.h(0,g)
if(e==null){s.aC(0)
s.k(0,g,c+f.eV(A.j5(m.bl(q,c))))
return}if(c<e)return
h=f.ew(A.j5(m.bl(q,c)))
if(h==null||b.aO(q,h,c)!=null){m.CW=c
b.df(c)}d.aJ()
return}},
aJ(){var s,r,q,p,o,n,m=this,l=m.at
l.toString
s=m.e.$0()
for(r=l.c0(),q=r.length,p=m.CW,o=0;o<r.length;r.length===q||(0,A.f)(r),++o){n=r[o]
B.a.j(p,new A.af(++m.cx,n))
if(n.a==="lastCard")m.ek(n.b,s)}while(p.length>40)B.a.T(p,0)
l=l.a.Q
if(l===B.E)m.id=s+m.y
if(l===B.C)m.as=B.M
m.cE()
if(m.as===B.M){B.a.aC(m.go)
m.Z()}l=m.z
if(l!=null)l.$0()},
ek(a,b){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=h.at.a.b
if(!(a>=0&&a<g.length))return A.a(g,a)
s=h.af(g[a].a)
r=h.c.fr
if(s!=null)q=(s.c||s.ax)&&h.f.A(100)<60
else q=!1
if(q)B.a.j(h.go,new A.bK(b+B.m.aR(r*(0.35+h.f.aD()*0.5)),s.a,A.q(["a","call"],t.N,t.z)))
for(q=g.length,p=h.f,o=0;o<g.length;g.length===q||(0,A.f)(g),++o){n=g[o]
m=n.a
l=h.af(m)
if(!(a<g.length))return A.a(g,a)
k=g[a]
if(m===k.a||l==null||!l.c)continue
j=h.c
if(j.id&&n.b===k.b)continue
k=p.A(100)
i=[12,35,60,75]
j=j.ok.a
if(!(j<i.length))return A.a(i,j)
if(k>=i[j])continue
B.a.j(h.go,new A.bK(b+B.m.aR(r*(0.45+p.aD()*0.5)),m,A.q(["a","report","g",a],t.N,t.z)))
break}},
b6(a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4=this,a5=a4.at,a6=a4.e.$0()
for(s=a4.Q,r=s.length,q=a4.d,p=a4.CW,o=t.J,n=t.N,m=t.z,l=t.eG,k=a7!=null,j=a4.cy,i=0;i<s.length;s.length===r||(0,A.f)(s),++i){h=s[i]
g=!0
if(!h.c)if(!h.as)if(h.z)g=k&&h.a!==a7
if(g)continue
if(k&&j.length!==0)q.$3(h.a,"chat",A.q(["l",j],n,m))
if(a5==null)continue
g=a5.a
f=h.a
e=g.O(0,f)
d=A.z(n,m)
d.k(0,"gid",a4.ax)
d.k(0,"v",g.bl(f,a6))
c=A.b([],l)
for(b=p.length,a=0;a<p.length;p.length===b||(0,A.f)(p),++a){a0=p[a]
a1=a0.b
a2=A.z(n,m)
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
if(J.jC(a3))a2.k(0,"c",A.P(a3))
a3=a1.r
if(a3.length!==0&&a1.w.t(0,e))a2.k(0,"x",A.P(a3))
c.push(A.b([a0.a,a2],o))}d.k(0,"e",c)
d.k(0,"at",++a4.cx)
if(g.Q===B.C)d.k(0,"over",a4.eS())
q.$3(f,"game",d)}},
cE(){return this.b6(null)},
eS(){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=null,e=g.at.a,d=g.e,c=A.lv(A.j5(e.bl(f,d.$0()))),b=c.length,a=t.S,a0=A.am(b,0,!1,a)
for(s=0;s<c.length;s=r){r=s+1
B.a.k(a0,c[s],r)}if(g.c.id){q=e.b
p=B.a.gm(c)
if(!(p>=0&&p<q.length))return A.a(q,p)
o=q[p].b
for(s=0;s<b;++s){if(!(s<q.length))return A.a(q,s)
B.a.k(a0,s,q[s].b===o?1:2)}}q=A.b([],t.f6)
for(p=e.b,n=p.length,m=0;m<p.length;p.length===n||(0,A.f)(p),++m)q.push(g.af(p[m].a))
p=g.w
if(!p)l=A.am(c.length,0,!1,a)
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
a.push(new A.dn(j,h,i,n!==!1))}l=A.nD(a)}d=d.$0()
b=g.ay
if(typeof d!=="number")return d.bp()
return A.q(["order",c,"ranks",a0,"deltas",l,"ranked",p,"sec",B.m.b7(d-b,1000)],t.N,t.z)},
aT(a,b){var s,r,q,p,o
t.x.a(b)
for(s=this.Q,r=s.length,q=this.d,p=0;p<s.length;s.length===r||(0,A.f)(s),++p){o=s[p]
if(!o.c&&!o.as&&o.z)q.$3(o.a,a,b)}},
bZ(){var s,r,q,p=this,o=p.a,n=p.as,m=p.c.W(),l=A.b([],t.X)
for(s=p.Q,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)l.push(s[q].W())
return A.q(["code",p.b,"host",o,"st",n.b,"cfg",m,"pub",p.r,"rk",p.w,"m",l,"at",++p.cx],t.N,t.z)},
Z(){this.aT("lobby",this.bZ())
var s=this.z
if(s!=null)s.$0()},
dm(){var s,r,q,p,o,n,m,l,k,j,i=this,h=i.e.$0(),g=i.a,f=i.c.W(),e=i.as,d=A.b([],t.X)
for(s=i.Q,r=s.length,q=0;q<s.length;s.length===r||(0,A.f)(s),++q)d.push(s[q].W())
s=i.ax
r=i.ay
p=i.cx
o=i.k1
n=i.ch
n=A.o(n,A.v(n).c)
m=i.id
l=i.db
k=i.dy
j=i.at
j=j==null?null:j.a.W()
return A.q(["now",h,"code",i.b,"host",g,"cfg",f,"pub",i.r,"rk",i.w,"st",e.b,"m",d,"gid",s,"start",r,"seq",p,"bots",o,"ban",n,"next",m,"cs",l,"es",k,"state",j],t.N,t.z)},
seN(a){this.z=t.g5.a(a)},
sdt(a){this.as=t.f5.a(a)}}
A.hz.prototype={
$1(a){t.G.a(a)
return!a.Q&&!a.as},
$S:6}
A.hs.prototype={
$1(a){t.G.a(a)
return!a.c&&a.z},
$S:6}
A.ht.prototype={
$1(a){return t.G.a(a).at},
$S:6}
A.hu.prototype={
$1(a){return t.G.a(a).Q},
$S:6}
A.hv.prototype={
$2(a,b){return typeof a=="string"&&a.length<=16?a:b},
$S:43}
A.hp.prototype={
$1(a){return t.G.a(a).b},
$S:18}
A.ho.prototype={
$1(a){return!this.a.t(0,A.u(a))},
$S:11}
A.hr.prototype={
$1(a){return t.G.a(a).d},
$S:18}
A.hq.prototype={
$1(a){return!this.a.t(0,A.u(a))},
$S:11}
A.hy.prototype={
$1(a){var s
t.G.a(a)
if(!a.as)s=!a.c&&!a.z
else s=!0
return s},
$S:6}
A.hw.prototype={
$1(a){t.G.a(a)
return!a.c&&!a.as&&a.z},
$S:6}
A.hx.prototype={
$1(a){return this.a-A.d(a)>8000},
$S:3}
A.iT.prototype={
$1(a){return B.e.b1("\u2022",a.h(0,0).length)},
$S:21}
A.cm.prototype={
a8(a){var s
if(this.a.a.c!==B.r)return this.c?13-a:a
s=a===2?15:a
return this.c?18-s:s}}
A.ix.prototype={
$1(a){return t.U.a(a).a},
$S:1}
A.iy.prototype={
$1(a){return this.a.t(0,t.U.a(a).a)},
$S:0}
A.iz.prototype={
$1(a){return t.U.a(a).d!=null},
$S:0}
A.iA.prototype={
$1(a){return t.U.a(a).c!==this.a.c},
$S:0}
A.aB.prototype={}
A.ii.prototype={
$1(a){t.U.a(a)
return a.e!=null||a.f!=null||a.c!==B.a.gm(this.a).c},
$S:0}
A.ij.prototype={
$1(a){return A.ks(this.a,A.b([t.U.a(a)],t.Y))==null},
$S:0}
A.ik.prototype={
$1(a){return t.U.a(a).c!==B.a.gm(this.a).c},
$S:0}
A.iL.prototype={
$1(a){t.v.a(a)
if(A.bQ(this.a,a)==null)B.a.j(this.b,a)},
$S:46}
A.iM.prototype={
$1(a){t.U.a(a)
return a.e==null&&a.f==null},
$S:0}
A.iN.prototype={
$1(a){return t.v.a(a).length>1},
$S:7}
A.iO.prototype={
$1(a){return A.bQ(this.a,A.b([t.U.a(a)],t.Y))==null},
$S:0}
A.iP.prototype={
$1(a){return t.U.a(a).d==null},
$S:0}
A.iZ.prototype={
$1(a){var s=this,r=a.f.a,q=s.a
if(r===q){r=s.b.$2(a,q)
if(typeof r!=="number")return A.bn(r)
r=1000+r}else r=r===s.c?s.b.$2(a,q):-1
return r},
$S:1}
A.iv.prototype={
$1(a){var s,r,q,p,o,n,m
t.v.a(a)
s=A.b([],t.Y)
for(r=a.length,q=this.a,p=this.b,o=0;o<a.length;a.length===r||(0,A.f)(a),++o){n=a[o]
m=n.c
m=n.f.a===p?100+B.a.O(B.a3,m):B.a.O(B.aw,m)
if(m>q.a)s.push(n)}return s.length===0?a:s},
$S:23}
A.iC.prototype={
$1(a){return A.dM(t.U.a(a))===0},
$S:0}
A.iW.prototype={
$1(a){return t.U.a(a).c===B.a.gm(this.a).c},
$S:0}
A.iX.prototype={
$1(a){t.U.a(a)
return!(a.f!=null&&a.c===0)&&a.c!==14},
$S:0}
A.io.prototype={
$1(a){return t.U.a(a).c===B.a.gm(this.a).c},
$S:0}
A.ip.prototype={
$1(a){return t.U.a(a).f},
$S:47}
A.iq.prototype={
$1(a){return t.U.a(a).f==B.a.gm(this.a).f},
$S:0}
A.ir.prototype={
$1(a){return t.U.a(a).c===14},
$S:0}
A.iu.prototype={
$1(a){t.U.a(a)
return this.a&&a.c===14?1:a.c},
$S:1}
A.is.prototype={
$2(a,b){var s=t.U
s.a(a)
s.a(b)
s=this.a
return J.ax(s.$1(a),s.$1(b))},
$S:5}
A.it.prototype={
$1(a){return J.M(this.a.$1(t.U.a(a)),this.b)},
$S:0}
A.iV.prototype={
$2(a,b){return A.d(a)+A.dO(A.d(b))},
$S:4}
A.au.prototype={
a3(){return"Phase."+this.b}}
A.aH.prototype={
aP(a,b){var s=this.as,r=s.h(0,a)
r=(r==null?0:r)+b
s.k(0,a,r)
return r},
u(a){return this.aP(a,1)},
W(){var s=this
return A.q(["id",s.a,"tm",s.b,"hand",A.P(s.c),"rank",s.d,"el",s.e,"pts",s.f,"f",s.r,"lr",s.w,"pc",s.x,"w",s.y,"fr",s.z,"to",s.Q,"st",s.as],t.N,t.z)},
sak(a){this.c=t.v.a(a)},
sds(a){this.as=t.C.a(a)}}
A.bA.prototype={
W(){var s=this
return[s.a.b,s.b,s.c,s.d]}}
A.f8.prototype={
gN(){return new A.bl(this.el(),t.gL)},
el(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gN(a,b,c){if(b===1){p.push(c)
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
O(a,b){return B.a.V(this.b,new A.f9(b))},
a0(){var s,r=this,q=r.e
q=q.length===0?B.b:B.a.gI(q)
s=r.ay
return new A.cm(r.a,q,s<r.cy,s<r.db,r.z,r.go,r.k1)},
W(){var s,r,q,p,o,n,m,l,k,j=this,i=t.N,h=t.z,g=A.z(i,h),f=j.a
g.k(0,"cfg",f.W())
s=A.b([],t.X)
for(r=j.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.f)(r),++p)s.push(r[p].W())
g.k(0,"pl",s)
g.k(0,"draw",A.P(j.c))
g.k(0,"disc",A.P(j.d))
s=t.E
r=A.b([],s)
for(q=j.e,o=q.length,p=0;p<q.length;q.length===o||(0,A.f)(q),++p)r.push(A.P(q[p]))
g.k(0,"pile",r)
r=j.f
g.k(0,"top",r==null?null:r.gF())
g.k(0,"cur",j.r)
g.k(0,"dir",j.w)
g.k(0,"last",j.x)
r=j.y
r=A.o(r,A.v(r).c)
g.k(0,"passed",r)
r=j.z
r=A.o(r,A.v(r).c)
g.k(0,"drawn",r)
g.k(0,"ph",j.Q.b)
r=j.as
g.k(0,"pend",r==null?null:r.W())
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
for(l=j.k4,k=l.length,p=0;p<l.length;l.length===k||(0,A.f)(l),++p)s.push(A.P(l[p]))
l=j.ok
l=A.o(l,A.v(l).c)
k=j.p1
k=A.o(k,A.v(k).c)
g.D(0,A.q(["fall",f,"ask",r,"debt",q,"dv",o,"clm",n,"dead",m,"fr",s,"fd",l,"wt",k,"hz",j.p2,"die",j.p3,"sc",j.p4,"dp",j.R8,"inf",j.RG],i,h))}return g},
bl(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=a==null?-1:g.O(0,a),e=t.N,d=t.z,c=A.z(e,d)
c.k(0,"me",f)
s=g.a
c.k(0,"cfg",s.W())
r=A.b([],t.ez)
for(q=g.b,p=q.length,o=t.K,n=0;n<q.length;q.length===p||(0,A.f)(q),++n){m=q[n]
l=A.z(e,o)
l.k(0,"id",m.a)
l.k(0,"tm",m.b)
l.k(0,"n",m.c.length)
l.k(0,"rank",m.d)
l.k(0,"el",m.e)
l.k(0,"pts",m.f)
l.k(0,"f",m.r)
l.k(0,"lr",m.w)
l.k(0,"w",m.y>b)
if(g.Q===B.C)l.k(0,"st",m.as)
r.push(l)}c.k(0,"pl",r)
if(f<0||s.a.c===B.p)r=B.bt
else{if(!(f>=0&&f<q.length))return A.a(q,f)
r=A.P(q[f].c)}c.k(0,"hand",r)
c.k(0,"draw",g.c.length)
c.k(0,"seen",A.P(g.d))
s=s.a.c
if(s===B.w){r=A.b([],t.t)
for(p=g.e,o=p.length,n=0;n<p.length;p.length===o||(0,A.f)(p),++n)r.push(p[n].length)
c.k(0,"sz",r)}else{r=A.b([],t.E)
for(p=g.e,o=p.length,n=0;n<p.length;p.length===o||(0,A.f)(p),++n)r.push(A.P(p[n]))
c.k(0,"pile",r)}r=g.f
c.k(0,"top",r==null?null:r.gF())
c.k(0,"cur",g.r)
c.k(0,"dir",g.w)
c.k(0,"last",g.x)
r=g.y
r=A.o(r,A.v(r).c)
c.k(0,"passed",r)
if(f===g.r){r=g.z
r=A.o(r,A.v(r).c)}else r=B.bu
c.k(0,"drawn",r)
c.k(0,"drew",g.z.a!==0)
if(f>=0){if(!(f<q.length))return A.a(q,f)
r=q[f].x}else r=!1
c.k(0,"pc",r)
c.k(0,"ph",g.Q.b)
r=g.as
c.k(0,"pend",r==null?null:r.W())
c.k(0,"ex",g.at)
c.k(0,"r",g.ax)
c.k(0,"tn",g.ay)
c.k(0,"v",g.ch)
c.k(0,"left",g.CW-b)
c.k(0,"rleft",g.cx-b)
r=g.ay
q=g.cy
c.k(0,"rev",r<q?q-r:0)
r=g.ay
q=g.db
c.k(0,"sil",r<q?q-r:0)
r=g.ay
q=g.dx
c.k(0,"rush",r<q?q-r:0)
c.k(0,"dbl",g.dy)
c.k(0,"ord",g.fx)
if(s!==B.f){d=A.z(e,d)
d.k(0,"fall",g.fy)
d.k(0,"ask",g.go)
d.k(0,"debt",g.id)
d.k(0,"dv",g.k1)
d.k(0,"clm",g.k2)
d.k(0,"dead",g.k3)
if(g.k4.length!==0){s=A.b([],t.E)
for(r=g.k4,q=r.length,p=t.s,n=0;n<r.length;r.length===q||(0,A.f)(r),++n){k=r[n]
o=A.b([],p)
for(l=k.length,j=0;j<k.length;k.length===l||(0,A.f)(k),++j){i=k[j]
o.push(g.ok.t(0,i.a)?"":i.gF())}s.push(o)}d.k(0,"fr",s)}s=g.p1
s=A.o(s,A.v(s).c)
d.k(0,"wt",s)
s=g.p2
if(s.length!==0)d.k(0,"hz",s)
d.k(0,"die",g.p3)
s=g.p4
if(s.length!==0)d.k(0,"sc",s)
s=g.R8
if(s.length!==0)d.k(0,"dp",s)
e=A.z(e,t.S)
for(s=g.RG,s=new A.c4(s,A.v(s).i("c4<1,2>")).gv(0);s.n();){h=s.d
r=h.a
if(!B.e.dr(r,"_"))e.k(0,r,h.b)}d.k(0,"inf",e)
c.D(0,d)}return c},
saj(a){this.c=t.v.a(a)},
saq(a){this.d=t.v.a(a)},
saw(a){this.e=t.B.a(a)},
sag(a){this.y=t.I.a(a)},
sar(a){this.z=t.I.a(a)},
seP(a){this.Q=t.R.a(a)},
sbV(a){this.at=t.e.a(a)},
sbh(a){this.fx=t.L.a(a)},
sd5(a){this.fy=t.L.a(a)},
sd4(a){this.k3=t.L.a(a)},
sb_(a){this.k4=t.B.a(a)},
saZ(a){this.ok=t.I.a(a)},
sb0(a){this.p1=t.I.a(a)},
sbe(a){this.p2=t.e.a(a)},
saE(a){this.p4=t.L.a(a)},
sbc(a){this.R8=t.L.a(a)},
sd6(a){this.RG=t.C.a(a)}}
A.f9.prototype={
$1(a){return t.k.a(a).a===this.a},
$S:9}
A.bf.prototype={}
A.fa.prototype={
gdh(){var s=this.to.h(0,"tr")
return s==null?-1:s},
gbk(){var s,r,q,p,o=this.c.length,n=this.to.h(0,"lead")
if(n==null)n=0
s=this.p3
if(s.length!==o)return B.b
r=A.b([],t.Y)
for(q=0;q<o;++q){p=B.d.B(n+q,o)
if(!(p<s.length))return A.a(s,p)
p=s[p]
if(p.length!==0){p=B.a.gm(p)
if(p!=null)r.push(p)}}return r},
gav(){var s=this,r=!1
if(s.ay===B.h)if(s.to.h(0,"hold")==null){r=s.a
r=s.b.a.c===B.p?s.p4.t(0,r):s.x===r}return r},
gdc(){return this.ay===B.z&&B.a.E(this.CW,new A.fb(this))},
gN(){return new A.bl(this.em(),t.gL)},
em(){var s=this
return function(){var r=0,q=1,p=[],o,n,m
return function $async$gN(a,b,c){if(b===1){p.push(c)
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
gbi(){var s=this,r=s.r
r=r.length===0?B.b:B.a.gI(r)
return new A.cm(s.b,r,s.fr>0,s.fx>0,s.as,s.k2,s.k4)},
gal(){var s,r,q,p,o,n,m=this,l=m.x1
if(l===$){if(!m.gav())s=B.Q
else{switch(m.b.a.c.a){case 6:r=m.to.h(0,"bid")
if((r==null?0:r)===0){r=A.b([],t.u)
for(q=A.kF(m.d,m.gbk(),m.gdh()),p=q.length,o=t.Y,n=0;n<q.length;q.length===p||(0,A.f)(q),++n)r.push(A.b([q[n]],o))}else r=B.Q
break
case 7:r=A.b([],t.u)
for(q=m.to,q=A.kG(m.d,m.gbk(),q.h(0,"hb")===1,q.h(0,"first")===1),p=q.length,o=t.Y,n=0;n<q.length;q.length===p||(0,A.f)(q),++n)r.push(A.b([q[n]],o))
break
case 8:if(m.at){r=A.b([],t.u)
for(q=m.d,p=q.length,o=t.Y,n=0;n<q.length;q.length===p||(0,A.f)(q),++n)r.push(A.b([q[n]],o))}else r=B.Q
break
case 9:r=B.Q
break
default:r=A.bp(m.gbi(),m.d)
break}s=r}m.x1!==$&&A.nI()
l=m.x1=s}return l},
gd1(){var s,r=this,q=r.b.a.c
A:{s=!1
if(B.f===q){if(r.gav())s=r.r.length!==0||r.at||r.gal().length===0
break A}if(B.l===q||B.o===q){s=r.gav()&&r.at
break A}if(B.r===q){s=r.gav()&&r.r.length!==0
break A}break A}return s}}
A.fb.prototype={
$1(a){t.L.a(a)
if(0>=a.length)return A.a(a,0)
return a[0]===this.a.a},
$S:12}
A.h.prototype={}
A.iR.prototype={
$1(a){return A.ig(v.G.self).postMessage(B.ah.eB(a,null))},
$S:48}
A.iQ.prototype={
$1(a){var s,r,q=A.ig(a).data
q.toString
s=t.j.a(B.ah.ez(A.u(q),null))
q=this.a
r=q.a
if(r!=null)return r.eH(s)
r=this.b
q.a=A.lx(s,r)
r.$1(["ready"])},
$S:49};(function aliases(){var s=J.aQ.prototype
s.dz=s.p
s=A.e.prototype
s.dw=s.eU
s=A.X.prototype
s.dv=s.ao
s=A.cp.prototype
s.dA=s.a5})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._instance_1i,q=hunkHelpers._static_1,p=hunkHelpers._static_0,o=hunkHelpers.installStaticTearOff,n=hunkHelpers._instance_1u,m=hunkHelpers._instance_2u
s(J,"mK","lF",50)
r(J.r.prototype,"gac","t",17)
q(A,"mX","mY",21)
q(A,"na","m5",15)
q(A,"nb","m6",15)
q(A,"nc","m7",15)
p(A,"kE","n5",13)
r(A.av.prototype,"gac","t",17)
r(A.A.prototype,"gac","t",17)
q(A,"ng","mz",20)
o(A,"jp",1,null,["$3$onError$radix","$1"],["cK",function(a){return A.cK(a,null,null)}],52,0)
o(A,"nA",2,null,["$1$2","$2"],["kL",function(a,b){return A.kL(a,b,t.H)}],35,0)
n(A.X.prototype,"ge3","bS",29)
m(A.bU.prototype,"gcH","aW",16)
m(A.bX.prototype,"gcH","aW",16)
n(A.ch.prototype,"ge2","bQ",2)
n(A.cn.prototype,"gcY","ab",29)
s(A,"jx","dL",16)
q(A,"nE","nv",0)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.D,null)
q(A.D,[A.j8,J.d_,A.cj,J.b1,A.e,A.bV,A.N,A.a2,A.E,A.hN,A.bc,A.c7,A.Z,A.bh,A.b8,A.a3,A.aw,A.bs,A.aK,A.aI,A.hU,A.h4,A.cA,A.fn,A.c6,A.bb,A.c5,A.d4,A.dH,A.cs,A.id,A.ao,A.dB,A.dJ,A.cB,A.ap,A.dy,A.hW,A.dG,A.bj,A.A,A.cU,A.cW,A.i5,A.b4,A.dz,A.dh,A.ck,A.i2,A.er,A.aR,A.an,A.bD,A.dC,A.dD,A.dI,A.ae,A.cQ,A.l,A.hA,A.X,A.fc,A.dn,A.aj,A.hn,A.cm,A.aB,A.aH,A.bA,A.f8,A.bf,A.fa,A.h])
q(J.d_,[J.d2,J.c1,J.c2,J.bw,J.bx,J.bv,J.b9])
q(J.c2,[J.aQ,J.r,A.be,A.cc])
q(J.aQ,[J.di,J.bF,J.aF])
r(J.d1,A.cj)
r(J.fi,J.r)
q(J.bv,[J.c0,J.d3])
q(A.e,[A.bH,A.t,A.bd,A.n,A.co,A.c_,A.cu,A.dx,A.bl])
r(A.b2,A.bH)
r(A.ct,A.b2)
q(A.N,[A.b3,A.aG,A.dE])
q(A.a2,[A.cT,A.cZ,A.cS,A.dt,A.iH,A.iJ,A.i_,A.hZ,A.hY,A.hX,A.i8,A.ed,A.eb,A.ec,A.e0,A.e4,A.e5,A.e6,A.e7,A.e8,A.e9,A.e1,A.dZ,A.e3,A.eF,A.eC,A.eD,A.eE,A.es,A.ev,A.ew,A.eu,A.eJ,A.eK,A.eH,A.eI,A.ez,A.ex,A.fy,A.fE,A.fz,A.fA,A.fB,A.fC,A.fD,A.fx,A.h3,A.fG,A.fH,A.fJ,A.fK,A.fI,A.fL,A.fM,A.fN,A.fO,A.fP,A.h_,A.h1,A.h2,A.fQ,A.fT,A.fV,A.fW,A.eL,A.hL,A.hM,A.hG,A.hH,A.hI,A.hJ,A.hK,A.hB,A.hC,A.hD,A.hE,A.eN,A.eV,A.eO,A.eY,A.eW,A.eX,A.eT,A.eU,A.eZ,A.f0,A.eR,A.eP,A.f1,A.f6,A.f4,A.f5,A.f3,A.f7,A.dQ,A.dR,A.dS,A.ef,A.ft,A.fr,A.fs,A.fv,A.fu,A.fw,A.hS,A.dX,A.dY,A.dT,A.dU,A.dV,A.eq,A.ep,A.el,A.em,A.eo,A.eh,A.ei,A.ek,A.hb,A.ha,A.h8,A.h9,A.he,A.hg,A.hi,A.hk,A.hf,A.hl,A.hP,A.fg,A.ff,A.hz,A.hs,A.ht,A.hu,A.hp,A.ho,A.hr,A.hq,A.hy,A.hw,A.hx,A.iT,A.ix,A.iy,A.iz,A.iA,A.ii,A.ij,A.ik,A.iL,A.iM,A.iN,A.iO,A.iP,A.iZ,A.iv,A.iC,A.iW,A.iX,A.io,A.ip,A.iq,A.ir,A.iu,A.it,A.f9,A.fb,A.iR,A.iQ])
q(A.cT,[A.ee,A.fj,A.iI,A.fq,A.i6,A.i9,A.e_,A.e2,A.ea,A.et,A.ey,A.eA,A.eB,A.fZ,A.fY,A.fF,A.h0,A.fU,A.hF,A.f_,A.eS,A.eQ,A.f2,A.eg,A.hT,A.dW,A.ej,A.en,A.hc,A.h7,A.hd,A.hh,A.hj,A.hm,A.hR,A.hO,A.hQ,A.hv,A.is,A.iV])
q(A.E,[A.by,A.cq,A.d5,A.dw,A.dq,A.dA,A.c3,A.cN,A.az,A.cr,A.dv,A.bC,A.cV])
q(A.t,[A.K,A.ab,A.ac,A.c4])
q(A.K,[A.cl,A.y,A.bg,A.dF])
r(A.b5,A.bd)
r(A.bY,A.c_)
q(A.aw,[A.bI,A.bJ])
r(A.af,A.bI)
r(A.bK,A.bJ)
q(A.bs,[A.bW,A.b7])
q(A.aI,[A.bt,A.cz])
q(A.bt,[A.aC,A.aE])
r(A.bu,A.cZ)
r(A.cf,A.cq)
q(A.dt,[A.dr,A.br])
r(A.ba,A.aG)
q(A.cc,[A.c9,A.bz])
q(A.bz,[A.cv,A.cx])
r(A.cw,A.cv)
r(A.ca,A.cw)
r(A.cy,A.cx)
r(A.cb,A.cy)
q(A.ca,[A.d9,A.da])
q(A.cb,[A.db,A.dc,A.dd,A.de,A.df,A.cd,A.dg])
r(A.bL,A.dA)
q(A.cS,[A.i0,A.i1,A.ib,A.ia,A.im,A.fR,A.fS,A.fd,A.fe])
r(A.av,A.cz)
r(A.d6,A.c3)
r(A.fk,A.cU)
q(A.cW,[A.fm,A.fl])
r(A.i4,A.i5)
q(A.az,[A.bB,A.cY])
q(A.dz,[A.a6,A.Y,A.aV,A.ad,A.G,A.a4,A.R,A.aO,A.aA,A.a_,A.aT,A.au])
r(A.cn,A.X)
q(A.cn,[A.cP,A.cR,A.d7,A.d8,A.cp,A.dj,A.dl,A.ch])
q(A.cp,[A.bU,A.bX])
s(A.cv,A.A)
s(A.cw,A.a3)
s(A.cx,A.A)
s(A.cy,A.a3)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{c:"int",x:"double",a1:"num",m:"String",k:"bool",an:"Null",p:"List",D:"Object",S:"Map",J:"JSObject"},mangledNames:{},types:["k(l)","c(l)","c(c)","k(c)","c(c,c)","c(l,l)","k(aj)","k(p<l>)","l(l,l)","k(aH)","c(c,l)","k(m)","k(p<c>)","~()","an()","~(~())","c(l,c)","k(D?)","m(aj)","~(D?,D?)","@(@)","m(c8)","x(c)","p<l>(p<l>)","l(p<l>)","c(c,p<l>)","l()","c(p<l>,p<l>)","k(a6)","~(c)","c(Y)","m(k)","m(a_)","m(R)","c(p<l>)","0^(0^,0^)<a1>","c(ae,ae)","k(bf)","x(l)","c()","~(m,m,S<m,@>)","~(du)","an(~())","m(@,m)","an(@)","@(m)","~(p<l>)","ad?(l)","~(p<@>)","~(J)","c(@,@)","@(@,m)","c(m{onError:c(m)?,radix:c?})","m(a6)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.af&&a.b(c.a)&&b.b(c.b),"3;":(a,b,c)=>d=>d instanceof A.bK&&a.b(d.a)&&b.b(d.b)&&c.b(d.c)}}
A.mr(v.typeUniverse,JSON.parse('{"aF":"aQ","di":"aQ","bF":"aQ","nO":"be","d2":{"k":[],"B":[]},"c1":{"B":[]},"c2":{"J":[]},"aQ":{"J":[]},"r":{"p":["1"],"t":["1"],"J":[],"e":["1"]},"d1":{"cj":[]},"fi":{"r":["1"],"p":["1"],"t":["1"],"J":[],"e":["1"]},"b1":{"F":["1"]},"bv":{"x":[],"a1":[],"al":["a1"]},"c0":{"x":[],"c":[],"a1":[],"al":["a1"],"B":[]},"d3":{"x":[],"a1":[],"al":["a1"],"B":[]},"b9":{"m":[],"al":["m"],"h6":[],"B":[]},"bH":{"e":["2"]},"bV":{"F":["2"]},"b2":{"bH":["1","2"],"e":["2"],"e.E":"2"},"ct":{"b2":["1","2"],"bH":["1","2"],"t":["2"],"e":["2"],"e.E":"2"},"b3":{"N":["3","4"],"S":["3","4"],"N.K":"3","N.V":"4"},"by":{"E":[]},"t":{"e":["1"]},"K":{"t":["1"],"e":["1"]},"cl":{"K":["1"],"t":["1"],"e":["1"],"K.E":"1","e.E":"1"},"bc":{"F":["1"]},"bd":{"e":["2"],"e.E":"2"},"b5":{"bd":["1","2"],"t":["2"],"e":["2"],"e.E":"2"},"c7":{"F":["2"]},"y":{"K":["2"],"t":["2"],"e":["2"],"K.E":"2","e.E":"2"},"n":{"e":["1"],"e.E":"1"},"Z":{"F":["1"]},"co":{"e":["1"],"e.E":"1"},"bh":{"F":["1"]},"c_":{"e":["+(c,1)"],"e.E":"+(c,1)"},"bY":{"c_":["1"],"t":["+(c,1)"],"e":["+(c,1)"],"e.E":"+(c,1)"},"b8":{"F":["+(c,1)"]},"bg":{"K":["1"],"t":["1"],"e":["1"],"K.E":"1","e.E":"1"},"af":{"bI":[],"aw":[]},"bK":{"bJ":[],"aw":[]},"bs":{"S":["1","2"]},"bW":{"bs":["1","2"],"S":["1","2"]},"cu":{"e":["1"],"e.E":"1"},"aK":{"F":["1"]},"b7":{"bs":["1","2"],"S":["1","2"]},"bt":{"aI":["1"],"aU":["1"],"t":["1"],"e":["1"]},"aC":{"bt":["1"],"aI":["1"],"aU":["1"],"t":["1"],"e":["1"]},"aE":{"bt":["1"],"aI":["1"],"aU":["1"],"t":["1"],"e":["1"]},"cZ":{"a2":[],"aD":[]},"bu":{"a2":[],"aD":[]},"cf":{"E":[]},"d5":{"E":[]},"dw":{"E":[]},"cA":{"k6":[]},"a2":{"aD":[]},"cS":{"a2":[],"aD":[]},"cT":{"a2":[],"aD":[]},"dt":{"a2":[],"aD":[]},"dr":{"a2":[],"aD":[]},"br":{"a2":[],"aD":[]},"dq":{"E":[]},"aG":{"N":["1","2"],"ja":["1","2"],"S":["1","2"],"N.K":"1","N.V":"2"},"ab":{"t":["1"],"e":["1"],"e.E":"1"},"c6":{"F":["1"]},"ac":{"t":["1"],"e":["1"],"e.E":"1"},"bb":{"F":["1"]},"c4":{"t":["aR<1,2>"],"e":["aR<1,2>"],"e.E":"aR<1,2>"},"c5":{"F":["aR<1,2>"]},"ba":{"aG":["1","2"],"N":["1","2"],"ja":["1","2"],"S":["1","2"],"N.K":"1","N.V":"2"},"bI":{"aw":[]},"bJ":{"aw":[]},"d4":{"lV":[],"h6":[]},"dH":{"ci":[],"c8":[]},"dx":{"e":["ci"],"e.E":"ci"},"cs":{"F":["ci"]},"be":{"J":[],"B":[]},"cc":{"J":[]},"c9":{"jI":[],"J":[],"B":[]},"bz":{"aa":["1"],"J":[]},"ca":{"A":["x"],"p":["x"],"aa":["x"],"t":["x"],"J":[],"e":["x"],"a3":["x"]},"cb":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"]},"d9":{"A":["x"],"p":["x"],"aa":["x"],"t":["x"],"J":[],"e":["x"],"a3":["x"],"B":[],"A.E":"x"},"da":{"A":["x"],"p":["x"],"aa":["x"],"t":["x"],"J":[],"e":["x"],"a3":["x"],"B":[],"A.E":"x"},"db":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"dc":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"dd":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"de":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"df":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"cd":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"dg":{"A":["c"],"p":["c"],"aa":["c"],"t":["c"],"J":[],"e":["c"],"a3":["c"],"B":[],"A.E":"c"},"dA":{"E":[]},"bL":{"E":[]},"cB":{"du":[]},"ap":{"F":["1"]},"bl":{"e":["1"],"e.E":"1"},"av":{"aI":["1"],"jT":["1"],"aU":["1"],"t":["1"],"e":["1"]},"bj":{"F":["1"]},"N":{"S":["1","2"]},"aI":{"aU":["1"],"t":["1"],"e":["1"]},"cz":{"aI":["1"],"aU":["1"],"t":["1"],"e":["1"]},"dE":{"N":["m","@"],"S":["m","@"],"N.K":"m","N.V":"@"},"dF":{"K":["m"],"t":["m"],"e":["m"],"K.E":"m","e.E":"m"},"c3":{"E":[]},"d6":{"E":[]},"x":{"a1":[],"al":["a1"]},"b4":{"al":["b4"]},"c":{"a1":[],"al":["a1"]},"p":{"t":["1"],"e":["1"]},"a1":{"al":["a1"]},"ci":{"c8":[]},"aU":{"t":["1"],"e":["1"]},"m":{"al":["m"],"h6":[]},"dz":{"ai":[]},"cN":{"E":[]},"cq":{"E":[]},"az":{"E":[]},"bB":{"E":[]},"cY":{"E":[]},"cr":{"E":[]},"dv":{"E":[]},"bC":{"E":[]},"cV":{"E":[]},"dh":{"E":[]},"ck":{"E":[]},"bD":{"lZ":[]},"dC":{"jd":[]},"dD":{"jd":[]},"a6":{"ai":[]},"Y":{"ai":[]},"aV":{"ai":[]},"ad":{"ai":[]},"G":{"ai":[]},"a4":{"ai":[]},"R":{"ai":[]},"aO":{"ai":[]},"aA":{"ai":[]},"a_":{"ai":[]},"cP":{"X":[]},"cR":{"X":[]},"d7":{"X":[]},"d8":{"X":[]},"cp":{"X":[]},"bU":{"X":[]},"bX":{"X":[]},"dj":{"X":[]},"dl":{"X":[]},"ch":{"X":[]},"cn":{"X":[]},"aT":{"ai":[]},"au":{"ai":[]},"lB":{"p":["c"],"t":["c"],"e":["c"]},"m3":{"p":["c"],"t":["c"],"e":["c"]},"m2":{"p":["c"],"t":["c"],"e":["c"]},"lz":{"p":["c"],"t":["c"],"e":["c"]},"m0":{"p":["c"],"t":["c"],"e":["c"]},"lA":{"p":["c"],"t":["c"],"e":["c"]},"m1":{"p":["c"],"t":["c"],"e":["c"]},"lk":{"p":["x"],"t":["x"],"e":["x"]},"ll":{"p":["x"],"t":["x"],"e":["x"]}}'))
A.mq(v.typeUniverse,JSON.parse('{"bz":1,"cz":1,"cU":2,"cW":2}'))
var u={c:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.V
return{bj:s("aA"),h:s("a_"),e8:s("al<@>"),cZ:s("aO"),fu:s("b4"),gw:s("t<@>"),bU:s("E"),Z:s("aD"),U:s("l"),fp:s("h"),dI:s("G"),A:s("aE<R>"),V:s("R"),hf:s("e<@>"),Y:s("r<l>"),m:s("r<h>"),u:s("r<p<l>>"),eG:s("r<p<D>>"),E:s("r<p<m>>"),gP:s("r<p<@>>"),p:s("r<p<c>>"),fq:s("r<p<l?>>"),ez:s("r<S<m,D>>"),X:s("r<S<m,@>>"),J:s("r<D>"),c:s("r<aH>"),cO:s("r<bf>"),h1:s("r<dn>"),cA:s("r<+(c,h)>"),n:s("r<+(c,c)>"),ej:s("r<+(c,m,S<m,@>)>"),d:s("r<aj>"),s:s("r<m>"),r:s("r<a6>"),dA:s("r<ae>"),f7:s("r<k>"),w:s("r<x>"),b:s("r<@>"),t:s("r<c>"),bS:s("r<l?>"),f6:s("r<aj?>"),T:s("c1"),o:s("J"),W:s("aF"),aU:s("aa<@>"),v:s("p<l>"),B:s("p<p<l>>"),e:s("p<p<c>>"),dy:s("p<m>"),aJ:s("p<ae>"),j:s("p<@>"),L:s("p<c>"),x:s("S<m,@>"),C:s("S<m,c>"),f:s("S<@,@>"),d_:s("y<Y,c>"),bx:s("y<m,k>"),bt:s("y<m,c>"),eJ:s("y<k,m>"),fV:s("y<c,c>"),eI:s("y<l,ad?>"),P:s("an"),K:s("D"),R:s("au"),e_:s("ad"),k:s("aH"),a:s("Y"),bI:s("bf"),gT:s("nQ"),bQ:s("+()"),D:s("ci"),G:s("aj"),f5:s("aT"),I:s("aU<c>"),l:s("k6"),N:s("m"),gQ:s("m(c8)"),g9:s("m(k)"),_:s("a6"),aF:s("du"),dm:s("B"),ak:s("bF"),cc:s("n<m>"),gU:s("n<a6>"),dD:s("n<c>"),fj:s("Z<m>"),g2:s("ae"),gL:s("bl<c>"),y:s("k"),bB:s("k(m)"),a2:s("k(a6)"),fT:s("k(c)"),i:s("x"),z:s("@"),S:s("c"),gz:s("c(Y)"),e4:s("c(m)"),dF:s("c(c)"),eH:s("jK<an>?"),an:s("J?"),g:s("p<@>?"),fF:s("S<@,@>?"),Q:s("D?"),ft:s("ad?(l)"),dk:s("m?"),ey:s("m(c8)?"),O:s("dG?"),fQ:s("k?"),cD:s("x?"),h6:s("c?"),ck:s("c(m)?"),cg:s("a1?"),g5:s("~()?"),H:s("a1"),q:s("~"),M:s("~()"),fH:s("~(m,@)"),F:s("~(du)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.bg=J.d_.prototype
B.a=J.r.prototype
B.d=J.c0.prototype
B.m=J.bv.prototype
B.e=J.b9.prototype
B.bh=J.aF.prototype
B.bi=J.c2.prototype
B.ax=A.c9.prototype
B.az=J.di.prototype
B.aa=J.bF.prototype
B.A=new A.aA(0,"easy")
B.ab=new A.aA(1,"normal")
B.ac=new A.aA(2,"hard")
B.ad=new A.aA(3,"expert")
B.ae=new A.bu(A.nA(),A.V("bu<c>"))
B.af=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.aD=function() {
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
B.aI=function(getTagFallback) {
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
B.aE=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.aH=function(hooks) {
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
B.aG=function(hooks) {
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
B.aF=function(hooks) {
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
B.ag=function(hooks) { return hooks; }

B.ah=new A.fk()
B.aJ=new A.dh()
B.i=new A.hN()
B.W=new A.hW()
B.aK=new A.dC()
B.aL=new A.aB(0,!1,!1,!0,!1)
B.ai=new A.aB(0,!1,!1,!1,!0)
B.aj=new A.aB(0,!0,!1,!1,!1)
B.ak=new A.aB(0,!1,!1,!1,!1)
B.aM=new A.aB(2,!1,!1,!1,!1)
B.al=new A.aB(0,!1,!0,!1,!1)
B.X=new A.aO(0,"none")
B.aW=new A.aO(1,"one")
B.am=new A.aO(2,"untilPlayable")
B.aX=new A.b4(12e4)
B.f=new A.a4(10,"chaos")
B.aZ=new A.G(B.f,0,"classic")
B.Y=new A.G(B.f,5,"duel")
B.l=new A.a4(0,"quinze")
B.r=new A.a4(1,"president")
B.o=new A.a4(2,"huit")
B.w=new A.a4(3,"menteur")
B.p=new A.a4(4,"bataille")
B.t=new A.a4(5,"chevaux")
B.u=new A.a4(6,"belote")
B.q=new A.a4(7,"dame")
B.v=new A.a4(8,"rami")
B.x=new A.a4(9,"puissance4")
B.J=new A.R(0,"stack")
B.N=new A.R(1,"blackLoses")
B.O=new A.R(2,"keepDrawing")
B.Z=new A.R(3,"revolution")
B.a_=new A.R(4,"twoCloses")
B.P=new A.R(5,"twoLoses")
B.a0=new A.R(6,"equalSkips")
B.a1=new A.R(7,"deepWar")
B.y=new A.R(8,"exactHome")
B.bj=new A.fl(null)
B.bk=new A.fm(null)
B.bl=s([0,1,-1],t.t)
B.bm=s([0,1,-1,2],t.t)
B.an=s([0,-4,-9,-9],t.w)
B.ao=s([4,4.8,5.2,5.2],t.w)
B.bn=s([1,-1],t.t)
B.ap=s([2,4,6,7],t.t)
B.aq=s(["robot","cat","ghost","owl","alien","fox","panda","ninja","pirate","wizard","skull"],t.s)
B.j=new A.Y("A",0,"attack")
B.T=new A.Y("S",1,"swap")
B.aC=new A.Y("R",2,"reverse")
B.S=new A.Y("B",3,"block")
B.aB=new A.Y("D",4,"domination")
B.H=new A.Y("H",5,"shield")
B.aA=new A.Y("C",6,"chaos")
B.U=new A.Y("V",7,"steal")
B.K=s([B.j,B.T,B.aC,B.S,B.aB,B.H,B.aA,B.U],A.V("r<Y>"))
B.ar=s([0,1,4,16,0],t.t)
B.bo=s(["Nova","Pixel","Orion","Luna","Rico","Maya","Axel","Zephyr","Iris","Kenzo","Jade","Milo","Saphir","Echo","Nyx","Tango","Vega","Oscar","Ruby","Blaze","Yuki","Loki","Alba","Dash"],t.s)
B.aN=new A.a_(0,"storm")
B.aO=new A.a_(1,"reversal")
B.aP=new A.a_(2,"reshuffle")
B.aQ=new A.a_(3,"royalTax")
B.aR=new A.a_(4,"revolution")
B.aS=new A.a_(5,"doublePower")
B.aT=new A.a_(6,"silence")
B.aU=new A.a_(7,"rush")
B.aV=new A.a_(8,"gift")
B.bp=s([B.aN,B.aO,B.aP,B.aQ,B.aR,B.aS,B.aT,B.aU,B.aV],A.V("r<a_>"))
B.z=new A.au(0,"exchange")
B.h=new A.au(1,"turn")
B.L=new A.au(2,"reaction")
B.E=new A.au(3,"roundEnd")
B.C=new A.au(4,"gameEnd")
B.as=s([B.z,B.h,B.L,B.E,B.C],A.V("r<au>"))
B.bq=s([B.J,B.N,B.O,B.Z,B.a_,B.P,B.a0,B.a1,B.y],A.V("r<R>"))
B.bA=new A.af(0,1)
B.bB=new A.af(1,0)
B.bC=new A.af(1,1)
B.bD=new A.af(1,-1)
B.at=s([B.bA,B.bB,B.bC,B.bD],t.n)
B.br=s([B.X,B.aW,B.am],A.V("r<aO>"))
B.bL=new A.a6("r",0,"red")
B.bJ=new A.a6("b",1,"blue")
B.bK=new A.a6("g",2,"green")
B.bM=new A.a6("y",3,"yellow")
B.a2=s([B.bL,B.bJ,B.bK,B.bM],t.r)
B.a6=new A.aT(0,"lobby")
B.k=new A.aT(1,"playing")
B.M=new A.aT(2,"finished")
B.bs=s([B.a6,B.k,B.M],A.V("r<aT>"))
B.bZ=s([1,2,3,4,5,6,7,8,9,10,11,12],t.t)
B.b=s([],t.Y)
B.Q=s([],t.u)
B.bt=s([],t.s)
B.bu=s([],t.t)
B.n=s([],t.b)
B.au=s([],t.n)
B.a9=new A.aV("X",0,"skip")
B.a8=new A.aV("Q",1,"turn")
B.V=new A.aV("+",2,"plus")
B.a7=new A.aV("*",3,"wild")
B.bv=s([B.a9,B.a8,B.V,B.a7],A.V("r<aV>"))
B.bw=s([B.A,B.ab,B.ac,B.ad],A.V("r<aA>"))
B.b_=new A.G(B.f,1,"president")
B.b0=new A.G(B.f,2,"colors")
B.b1=new A.G(B.f,3,"extreme")
B.b2=new A.G(B.f,4,"turbo")
B.b3=new A.G(B.f,6,"survival")
B.b4=new A.G(B.f,7,"teams")
B.b5=new A.G(B.f,8,"tournament")
B.b6=new A.G(B.f,9,"custom")
B.aY=new A.G(B.l,10,"quinze")
B.b7=new A.G(B.r,11,"pres")
B.b8=new A.G(B.o,12,"huit")
B.b9=new A.G(B.w,13,"menteur")
B.ba=new A.G(B.p,14,"bataille")
B.bb=new A.G(B.t,15,"chevaux")
B.bc=new A.G(B.u,16,"belote")
B.bd=new A.G(B.q,17,"dame")
B.be=new A.G(B.v,18,"rami")
B.bf=new A.G(B.x,19,"puissance4")
B.bx=s([B.aZ,B.b_,B.b0,B.b1,B.b2,B.Y,B.b3,B.b4,B.b5,B.b6,B.aY,B.b7,B.b8,B.b9,B.ba,B.bb,B.bc,B.bd,B.be,B.bf],A.V("r<G>"))
B.a3=s([7,8,12,13,10,14,9,11],t.t)
B.av=s([0,1,5,20,0],t.t)
B.aw=s([7,8,9,11,12,13,10,14],t.t)
B.a4=s([3,2,4,1,5,0,6],t.t)
B.by=s([4,4,4,4,6,6,8,8,15],t.t)
B.G=new A.ad("s",0,"spade")
B.F=new A.ad("h",1,"heart")
B.a5=new A.ad("c",2,"club")
B.ay=new A.ad("d",3,"diamond")
B.B=s([B.G,B.F,B.a5,B.ay],A.V("r<ad>"))
B.c_=new A.b7([B.j,4,B.T,4,B.aC,4,B.S,4,B.aB,4,B.H,4,B.aA,4,B.U,4],A.V("b7<Y,c>"))
B.R={}
B.D=new A.bW(B.R,[],A.V("bW<@,@>"))
B.bI=new A.aE([B.J,B.N,B.O],t.A)
B.bF=new A.aE([B.Z,B.a_,B.P,B.a0],t.A)
B.bH=new A.aE([B.J,B.O],t.A)
B.I=new A.aC(B.R,0,A.V("aC<R>"))
B.bE=new A.aE([B.a1],t.A)
B.bG=new A.aE([B.y],t.A)
B.bz=new A.b7([B.l,B.bI,B.r,B.bF,B.o,B.bH,B.w,B.I,B.p,B.bE,B.t,B.bG,B.u,B.I,B.q,B.I,B.v,B.I,B.x,B.I,B.f,B.I],A.V("b7<a4,aU<R>>"))
B.c0=new A.aC(B.R,0,A.V("aC<a_>"))
B.c=new A.aC(B.R,0,A.V("aC<c>"))
B.bN=A.ar("nL")
B.bO=A.ar("jI")
B.bP=A.ar("lk")
B.bQ=A.ar("ll")
B.bR=A.ar("lz")
B.bS=A.ar("lA")
B.bT=A.ar("lB")
B.bU=A.ar("D")
B.bV=A.ar("m0")
B.bW=A.ar("m1")
B.bX=A.ar("m2")
B.bY=A.ar("m3")})();(function staticFields(){$.i3=null
$.ag=A.b([],t.J)
$.jZ=null
$.jG=null
$.jF=null
$.kI=null
$.kC=null
$.kN=null
$.iE=null
$.iK=null
$.js=null
$.i7=A.b([],A.V("r<p<D>?>"))
$.bM=null
$.cG=null
$.cH=null
$.jl=!1
$.bi=B.W
$.jM=A.z(t.N,t.U)})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"nN","kQ",()=>A.iF("_$dart_dartClosure"))
s($,"nM","jy",()=>A.iF("_$dart_dartClosure_dartJSInterop"))
s($,"o3","l2",()=>A.b([new J.d1()],A.V("r<cj>")))
s($,"nR","kS",()=>A.aJ(A.hV({
toString:function(){return"$receiver$"}})))
s($,"nS","kT",()=>A.aJ(A.hV({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"nT","kU",()=>A.aJ(A.hV(null)))
s($,"nU","kV",()=>A.aJ(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"nX","kY",()=>A.aJ(A.hV(void 0)))
s($,"nY","kZ",()=>A.aJ(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"nW","kX",()=>A.aJ(A.k8(null)))
s($,"nV","kW",()=>A.aJ(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"o_","l0",()=>A.aJ(A.k8(void 0)))
s($,"nZ","l_",()=>A.aJ(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"o0","jz",()=>A.m4())
s($,"o1","cM",()=>A.jv(B.bU))
s($,"nP","kR",()=>{var r=new A.dD(new DataView(new ArrayBuffer(8)))
r.dC()
return r})
s($,"o2","l1",()=>A.k2("\\b(connard|connasse|salope|pute|encul[\xe9e]s?|batard|b[\xe2a]tard|fdp|ntm|pd|n[\xe9e]gre|fuck\\w*|bitch|nigg\\w+|faggot|cunt|whore)\\b",!1,!0))})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.be,SharedArrayBuffer:A.be,ArrayBufferView:A.cc,DataView:A.c9,Float32Array:A.d9,Float64Array:A.da,Int16Array:A.db,Int32Array:A.dc,Int8Array:A.dd,Uint16Array:A.de,Uint32Array:A.df,Uint8ClampedArray:A.cd,CanvasPixelArray:A.cd,Uint8Array:A.dg})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.bz.$nativeSuperclassTag="ArrayBufferView"
A.cv.$nativeSuperclassTag="ArrayBufferView"
A.cw.$nativeSuperclassTag="ArrayBufferView"
A.ca.$nativeSuperclassTag="ArrayBufferView"
A.cx.$nativeSuperclassTag="ArrayBufferView"
A.cy.$nativeSuperclassTag="ArrayBufferView"
A.cb.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$2$0=function(){return this()}
Function.prototype.$1$2=function(a,b){return this(a,b)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.nx
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()