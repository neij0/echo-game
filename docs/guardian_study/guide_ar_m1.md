<div dir="rtl">

# دليل المرحلة 1: بناء Blockout الحارس بيدك

هذا الدليل لك أنت، تبني فيه النسخة بيدك من الصفر، بدون أي سكربت.

> **للتعلّم فقط.** لا تعمل Append أو Copy من ملف الدراسة. موديل اللعبة النهائي لازم يكون من يدك.
> احفظ شغلك في ملف جديد خاص فيك، مثلاً <code dir="ltr">art/guardian/guardian_model.blend</code>.

**عن الصور:** Blender عندي يشتغل بدون نافذة، فالصور هنا رندر لخطوات البناء، مو لقطات من الواجهة.
عشان كذا كتبت اسم كل قائمة ومكانها بالكلام.

**الأرقام:** كلها بالمتر، ومقاسة من v5. لا تحتاج دقة بالمليمتر. فرق 1 سم ما يضر.

> **هذي النسخة المحسّنة.** لو كنت بديت بالأرقام القديمة، هذا اللي تغيّر:
>
> | القسم | وش تغيّر |
> |---|---|
> | 5.1 | الخوذة أكبر 12%، والرأس من فوق باقي على 2.02 |
> | 5.3 و 5.4 | صدر أعرض وأبرز، وعليه درع أمامي و V ذهبي. والخصر أعلى |
> | 5.5 و 5.6 | الساق والركبة والجزمة أعرض |
> | 5.7 و 5.8 | الذراع أعرض (الحين أنحف من v5 بحوالي 9% بس)، واليد أكبر |
> | 5.9 | درع الكتف طريقته جديدة: صفائح مايلة لبرّا بدل القبّة |
> | 5.10 | ثلاث صفائح كل جهة، وصفيحتين V في النص. القماش الأزرق انشال |
> | 5.11 | الوشاح أخف من قدام |
> | 5.12 | أطراف القرون أسمك شوي. الحجم نفسه |
> | 5.13 | V ذهبي على الظهر |
> | 5.14 | مقبض السيف أطول |
> | 7 | مفصل جديد <code dir="ltr">apron</code>، وأماكن <code dir="ltr">spine</code> و <code dir="ltr">chest</code> و <code dir="ltr">tasset</code> تغيّرت |
> | 8 | كل أرقام الوضعيات جديدة، ومعها وقفة مرتاحة <code dir="ltr">relaxed</code> |

## المحتوى

1. [فكرة الـ Blockout](#s1)
2. [تجهيز Blender](#s2)
3. [وضع صورة v5](#s3)
4. [التقنية الأساسية: أسطوانة وحلقات](#s4)
5. [بناء القطع](#s5)
6. [الجهة الثانية (Mirror)](#s6)
7. [المفاصل المؤقتة (Empties)](#s7)
8. [تجربة الوضعيات](#s8)
9. [اختبار الـ Silhouette وكاميرا اللعبة](#s9)
10. [فحص النظافة](#s10)
11. [أخطاء شائعة وحلولها](#s11)
12. [قائمة التسليم](#s12)

<a id="s1"></a>

## 1. فكرة الـ Blockout

الـ Blockout كتل بسيطة تجاوب على سؤال واحد: **هل الحجم والشكل العام صح من كاميرا اللعبة؟**

- لا تضيف أي تفاصيل: لا حواف، لا نقوش، لا أصابع جميلة.
- عادي الكتل تدخل في بعض.
- عادي الـ Topology يكون بسيط. الترتيب الحقيقي يبدأ في المرحلة 2.
- لو قطعة أخذت منك أكثر من 20 دقيقة، غالباً دخلت في التفاصيل. وقّف وارجع للشكل العام.

هذا ترتيب البناء. البرتقالي هو الجديد في كل خطوة:

![ترتيب البناء](m1r/steps/steps_order.jpg)

<a id="s2"></a>

## 2. تجهيز Blender

1. **File > New > General**، بعدها <code dir="ltr">A</code> ثم <code dir="ltr">X</code> ثم **Delete** عشان تمسح كل شيء.
2. من اليمين **Scene Properties** (أيقونة المخروط) **> Units**: خل Unit System = **Metric** و Unit Scale = **1.0** و Length = **Meters**.
   - *ليش؟* متر واحد في Blender = وحدة واحدة في Godot.
3. من فوق يمين الـ Viewport افتح **Viewport Overlays** (أيقونة دائرتين) وشغّل **Statistics** عشان تشوف عدد المثلثات.
4. اضغط <code dir="ltr">N</code> وافتح تبويب **Item**. هنا بتكتب أغلب الأرقام.
5. ما عندك Numpad؟ **Edit > Preferences > Input > Emulate Numpad**.
6. احفظ: <code dir="ltr">Ctrl+S</code>.

**الاتجاهات:** الحارس يناظر اتجاه <code dir="ltr">-Y</code> (يعني يناظرك في Front View، زر <code dir="ltr">Numpad 1</code>). يساره هو على <code dir="ltr">+X</code>، يعني على يمين شاشتك.

| الاختصار | وش يسوي |
|---|---|
| <code dir="ltr">Tab</code> | بين Object Mode و Edit Mode |
| <code dir="ltr">1</code> <code dir="ltr">2</code> <code dir="ltr">3</code> | في Edit Mode: نقاط، حواف، أوجه |
| <code dir="ltr">G</code> <code dir="ltr">R</code> <code dir="ltr">S</code> | تحريك، تدوير، تكبير. بعدها <code dir="ltr">X</code> أو <code dir="ltr">Y</code> أو <code dir="ltr">Z</code> ثم الرقم ثم <code dir="ltr">Enter</code> |
| <code dir="ltr">Ctrl+R</code> | Loop Cut |
| <code dir="ltr">Alt</code> + كليك يسار | تحديد حلقة كاملة |
| <code dir="ltr">Alt+Z</code> | X-Ray، تشوف وتحدد من خلال المجسم |
| <code dir="ltr">/</code> | Local View، تعزل القطعة لحالها |
| <code dir="ltr">Numpad 1</code> / <code dir="ltr">3</code> / <code dir="ltr">7</code> | أمام / جانب / فوق. ومع <code dir="ltr">Ctrl</code> الجهة المعاكسة |
| <code dir="ltr">F9</code> | تعديل آخر أمر، مثل عدد أضلاع الأسطوانة |
| <code dir="ltr">Ctrl+Z</code> | تراجع |

<a id="s3"></a>

## 3. وضع صورة v5

الصورة فيها ثلاث مناظر، فنحطها ثلاث مرات. كل مرة نحرّكها عشان المنظر المطلوب يجي في النص.

1. <code dir="ltr">Numpad 1</code>، ثم **Add (<code dir="ltr">Shift+A</code>) > Image > Reference** واختر <code dir="ltr">docs/ref/guardian_ref_v5.png</code>.
2. من اليمين **Object Data Properties** (أيقونة الصورة): خل **Size** = <code dir="ltr">4.894</code>.
   - *ليش هذا الرقم؟* عرض الصورة 1536 بكسل، وكل بكسل يساوي 0.003186 متر لما يكون رأس الخوذة على ارتفاع 2.02.
3. في نفس المكان فعّل **Opacity** وخلها <code dir="ltr">0.4</code>، وعند **Depth** اختر **Back**، وعند **Show In** أطفئ **Perspective**.
4. من <code dir="ltr">N &gt; Item</code> اكتب الموقع والدوران:

| المنظر | Location <code dir="ltr">X, Y, Z</code> | Rotation <code dir="ltr">X, Y, Z</code> | تشوفه من |
|---|---|---|---|
| أمام | <code dir="ltr">1.834, 1.5, 0.933</code> | <code dir="ltr">90, 0, 0</code> | <code dir="ltr">Numpad 1</code> |
| جانب | <code dir="ltr">-1.5, 0.957, 0.933</code> | <code dir="ltr">90, 0, 90</code> | <code dir="ltr">Numpad 3</code> |
| خلف | <code dir="ltr">0.059, -1.5, 0.933</code> | <code dir="ltr">90, 0, 180</code> | <code dir="ltr">Ctrl+Numpad 1</code> |

5. حدد الثلاث صور، واسحبهم لـ Collection جديد اسمه <code dir="ltr">Reference</code> (<code dir="ltr">M</code> ثم **New Collection**). بعدها اقفل التحديد من أيقونة السهم في الـ Outliner.

**نقطة تأكد:** حط مكعب مؤقت (<code dir="ltr">Shift+A &gt; Mesh &gt; Cube</code>) وخل Dimensions Z = <code dir="ltr">2.02</code> و Location Z = <code dir="ltr">1.01</code>. لازم قاعدته عند أسفل الجزمة، وسطحه عند رأس الخوذة بدون القرون. بعدها امسحه.

**غلطة شائعة:** الصورة ما تظهر؟ غالباً الـ Viewport في Perspective. اضغط <code dir="ltr">Numpad 5</code>.

<a id="s4"></a>

## 4. التقنية الأساسية: أسطوانة وحلقات

أكثر من نص الحارس ينبني بهذي الطريقة. **أتقنها على الخوذة، والباقي تكرار.**

![خطوات الخوذة](m1r/steps/steps_helmet.jpg)

1. **أسطوانة.** في Object Mode: <code dir="ltr">Shift+A &gt; Mesh &gt; Cylinder</code>. افتح <code dir="ltr">F9</code> واكتب Vertices = <code dir="ltr">12</code> و Radius = <code dir="ltr">0.1</code>.
   - *ليش 0.1؟* عشان الحساب سهل: <code dir="ltr">S X 1.5</code> يعني نص عرض 0.15.
2. **حلقات.** <code dir="ltr">Tab</code>، ثم <code dir="ltr">Ctrl+R</code> وحط الماوس على الجسم. لف العجلة لعدد القصّات، كليك يسار، ثم كليك يمين عشان تبقى مكانها.
   - عدد القصّات = عدد الحلقات في الجدول ناقص 2، لأن الأسطوانة عندها حلقتين جاهزة من فوق وتحت.
3. **شكّل كل حلقة.** ابدأ من الأسفل:
   - <code dir="ltr">Alt</code> + كليك على حافة أفقية من الحلقة، تتحدد كلها.
   - من <code dir="ltr">N &gt; Item</code> اختر **Global**، واكتب Median **X** و **Y** و **Z** من الجدول.
   - اكتب <code dir="ltr">S X</code> ثم الرقم ثم <code dir="ltr">Enter</code>. بعدها <code dir="ltr">S Y</code> ثم الرقم ثم <code dir="ltr">Enter</code>.
   - انتقل للحلقة اللي بعدها.
4. **نعّم الشكل.** ارجع Object Mode، كليك يمين ثم **Shade Auto Smooth**، والزاوية <code dir="ltr">30</code>.

**مهم:** لا تحرك القطعة أو تكبرها في Object Mode وأنت تستخدم الجداول. لو كبرتها بالغلط: <code dir="ltr">Ctrl+A &gt; Scale</code>.

**نقطة تأكد:** اضغط <code dir="ltr">Numpad 1</code> ثم <code dir="ltr">Numpad 3</code>. لازم حدود الأسطوانة تطابق حدود الصورة من الجهتين. لو تطابقت من الأمام بس، فالعمق (<code dir="ltr">S Y</code>) غلط.

**لو خربت حلقة:** <code dir="ltr">Ctrl+Z</code> لين ترجع. لا تعمل <code dir="ltr">S</code> ثاني فوق الغلط، لأن الأرقام محسوبة من نصف القطر 0.1.

<a id="s5"></a>

## 5. بناء القطع

سمِّ كل قطعة أول ما تخلصها (<code dir="ltr">F2</code>). القطع اللي لها يمين ويسار: ابنِ **اليسار فقط** وسمّها بـ <code dir="ltr">.L</code>. اليمين نطلعه بعدين مرة وحدة.

### 5.1 الخوذة <code dir="ltr">Helmet</code>: أسطوانة 12، و 6 قصّات

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.160</code> | <code dir="ltr">1.742</code> | <code dir="ltr">S X 0.18</code> | <code dir="ltr">S Y 0.18</code> |
| 2 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.122</code> | <code dir="ltr">1.770</code> | <code dir="ltr">S X 0.56</code> | <code dir="ltr">S Y 0.62</code> |
| 3 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.095</code> | <code dir="ltr">1.813</code> | <code dir="ltr">S X 0.94</code> | <code dir="ltr">S Y 1.05</code> |
| 4 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.084</code> | <code dir="ltr">1.869</code> | <code dir="ltr">S X 1.12</code> | <code dir="ltr">S Y 1.20</code> |
| 5 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.078</code> | <code dir="ltr">1.925</code> | <code dir="ltr">S X 1.13</code> | <code dir="ltr">S Y 1.18</code> |
| 6 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.072</code> | <code dir="ltr">1.973</code> | <code dir="ltr">S X 0.94</code> | <code dir="ltr">S Y 0.96</code> |
| 7 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.068</code> | <code dir="ltr">2.004</code> | <code dir="ltr">S X 0.58</code> | <code dir="ltr">S Y 0.62</code> |
| 8 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.066</code> | <code dir="ltr">2.020</code> | <code dir="ltr">S X 0.16</code> | <code dir="ltr">S Y 0.18</code> |

الأرقام فوق فيها تكبير الـ 12% من البداية. **لا تكبّرها مرة ثانية.**

- **حافة الوجه:** من <code dir="ltr">Numpad 1</code> حدد نقاط العمود اللي في النص من قدام، بدون أول وآخر حلقة. ثم <code dir="ltr">G Y -0.009</code>.
- **العيون <code dir="ltr">Eyes</code>:** <code dir="ltr">Shift+A &gt; Mesh &gt; Plane</code> عند <code dir="ltr">0.055, -0.191, 1.868</code>، عرضها 4.9 سم وارتفاعها 2.2 سم. ارفع الطرف الخارجي سنتيمتر عشان النظرة تكون هادية وحازمة. الثانية نسخة على <code dir="ltr">-0.055</code>.
- **تأكد:** ما فيه فم. والخوذة ملساء.

### 5.2 الرقبة <code dir="ltr">Neck</code>: أسطوانة 8، بدون قصّات

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">1.660</code> | <code dir="ltr">S X 0.75</code> | <code dir="ltr">S Y 0.80</code> |
| 2 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.050</code> | <code dir="ltr">1.820</code> | <code dir="ltr">S X 0.62</code> | <code dir="ltr">S Y 0.66</code> |

### 5.3 الصدر <code dir="ltr">Chest</code>: أسطوانة 12، و 6 قصّات

![خطوات الصدر](m1r/steps/steps_chest.jpg)

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.022</code> | <code dir="ltr">1.225</code> | <code dir="ltr">S X 1.48</code> | <code dir="ltr">S Y 1.24</code> |
| 2 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.038</code> | <code dir="ltr">1.285</code> | <code dir="ltr">S X 1.61</code> | <code dir="ltr">S Y 1.43</code> |
| 3 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.045</code> | <code dir="ltr">1.375</code> | <code dir="ltr">S X 1.90</code> | <code dir="ltr">S Y 1.68</code> |
| 4 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.043</code> | <code dir="ltr">1.465</code> | <code dir="ltr">S X 2.28</code> | <code dir="ltr">S Y 1.95</code> |
| 5 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.030</code> | <code dir="ltr">1.545</code> | <code dir="ltr">S X 2.48</code> | <code dir="ltr">S Y 2.03</code> |
| 6 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.008</code> | <code dir="ltr">1.615</code> | <code dir="ltr">S X 2.34</code> | <code dir="ltr">S Y 1.84</code> |
| 7 | <code dir="ltr">0.000</code> | <code dir="ltr">0.008</code> | <code dir="ltr">1.675</code> | <code dir="ltr">S X 1.82</code> | <code dir="ltr">S Y 1.45</code> |
| 8 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">1.710</code> | <code dir="ltr">S X 1.10</code> | <code dir="ltr">S Y 1.00</code> |

- زي الخوذة: حرّك العمود الأمامي <code dir="ltr">G Y -0.012</code>، بس للحلقات اللي ارتفاعها بين 1.25 و 1.6.
- **تأكد:** من قدام الشكل مثلث مقلوب، عريض فوق ويدخل للخصر بنعومة. لو الخصر صار رفيع زي الدبور، كبّر الحلقتين 1 و 2.

**الدرع الأمامي <code dir="ltr">BreastPlate</code>** (الصورة 4):
1. <code dir="ltr">Shift+A &gt; Mesh &gt; Grid</code>، ومن <code dir="ltr">F9</code>: X Subdivisions = <code dir="ltr">6</code> و Y Subdivisions = <code dir="ltr">3</code>. بعدها <code dir="ltr">R X 90</code>، وحطه قدام الصدر عند <code dir="ltr">Y = -0.35</code>.
2. خل العرض من <code dir="ltr">X -0.205</code> إلى <code dir="ltr">0.205</code>، والحافة العليا كلها على <code dir="ltr">Z = 1.600</code>.
3. نزّل الحافة السفلى على شكل V:

| مكان العمود <code dir="ltr">X</code> | ارتفاع الحافة السفلى <code dir="ltr">Z</code> |
|---|---|
| <code dir="ltr">0</code> (النص) | <code dir="ltr">1.335</code> |
| <code dir="ltr">±0.070</code> | <code dir="ltr">1.398</code> |
| <code dir="ltr">±0.140</code> | <code dir="ltr">1.446</code> |
| <code dir="ltr">±0.205</code> | <code dir="ltr">1.485</code> |

4. وزّع الصفّين اللي في النص بالتساوي بين فوق وتحت.
5. لصّقه على الصدر: **Add Modifier > Deform > Shrinkwrap**، و Target = <code dir="ltr">Chest</code>، و Wrap Method = **Project**، و Axis = **Y** بس مع **Positive**، و Snap Mode = **Above Surface**، و Offset = <code dir="ltr">0.005</code>. بعدها **Apply**.
   - *ليش Project؟* الخيار العادي (Nearest Surface Point) يسحب الأطراف لداخل حتى 8 سم ويخرّب الشكل. جربته.
6. Solidify <code dir="ltr">0.012</code>.

**شعار الصدر <code dir="ltr">Emblem</code>** (الصورة 5): V ذهبي بسيط، كتلة مؤقتة بس. Plane طويل عليه 5 قصّات، وعدّل أعمدته:

| مكان العمود <code dir="ltr">X</code> | فوق <code dir="ltr">Z</code> | تحت <code dir="ltr">Z</code> |
|---|---|---|
| <code dir="ltr">0</code> (النص) | <code dir="ltr">1.533</code> | <code dir="ltr">1.468</code> |
| <code dir="ltr">±0.045</code> | <code dir="ltr">1.560</code> | <code dir="ltr">1.520</code> |
| <code dir="ltr">±0.085</code> | <code dir="ltr">1.584</code> | <code dir="ltr">1.566</code> |
| <code dir="ltr">±0.118</code> (الطرف) | <code dir="ltr">1.604</code> | <code dir="ltr">1.599</code> |

حطه عند <code dir="ltr">Y = -0.35</code>، ولصّقه بنفس إعدادات Shrinkwrap على <code dir="ltr">BreastPlate</code>، بس Offset = <code dir="ltr">0.012</code>. ثم Solidify <code dir="ltr">0.012</code>.

### 5.4 الخصر <code dir="ltr">Waist</code> والحوض <code dir="ltr">Pelvis</code>: أسطوانة 12، وقصّة وحدة لكل واحد

الخصر:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">1.040</code> | <code dir="ltr">S X 1.56</code> | <code dir="ltr">S Y 1.20</code> |
| 2 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.010</code> | <code dir="ltr">1.160</code> | <code dir="ltr">S X 1.53</code> | <code dir="ltr">S Y 1.18</code> |
| 3 | <code dir="ltr">0.000</code> | <code dir="ltr">-0.026</code> | <code dir="ltr">1.290</code> | <code dir="ltr">S X 1.55</code> | <code dir="ltr">S Y 1.24</code> |

الحوض:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">0.860</code> | <code dir="ltr">S X 0.85</code> | <code dir="ltr">S Y 0.95</code> |
| 2 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">0.930</code> | <code dir="ltr">S X 1.65</code> | <code dir="ltr">S Y 1.25</code> |
| 3 | <code dir="ltr">0.000</code> | <code dir="ltr">0.000</code> | <code dir="ltr">1.100</code> | <code dir="ltr">S X 1.60</code> | <code dir="ltr">S Y 1.24</code> |

### 5.5 الرجل: <code dir="ltr">Thigh.L</code> و <code dir="ltr">Greave.L</code> و <code dir="ltr">KneePlate.L</code>

![خطوات الرجل](m1r/steps/steps_leg.jpg)

**الفخذ**، أسطوانة 10، و 3 قصّات:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.545</code> | <code dir="ltr">S X 0.82</code> | <code dir="ltr">S Y 0.86</code> |
| 2 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.600</code> | <code dir="ltr">S X 0.90</code> | <code dir="ltr">S Y 0.97</code> |
| 3 | <code dir="ltr">0.135</code> | <code dir="ltr">-0.005</code> | <code dir="ltr">0.700</code> | <code dir="ltr">S X 1.01</code> | <code dir="ltr">S Y 1.15</code> |
| 4 | <code dir="ltr">0.135</code> | <code dir="ltr">-0.017</code> | <code dir="ltr">0.850</code> | <code dir="ltr">S X 1.12</code> | <code dir="ltr">S Y 1.34</code> |
| 5 | <code dir="ltr">0.135</code> | <code dir="ltr">-0.010</code> | <code dir="ltr">0.960</code> | <code dir="ltr">S X 1.05</code> | <code dir="ltr">S Y 1.22</code> |

**الساق**، أسطوانة 8، و 5 قصّات:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.145</code> | <code dir="ltr">S X 1.06</code> | <code dir="ltr">S Y 1.07</code> |
| 2 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.180</code> | <code dir="ltr">S X 1.03</code> | <code dir="ltr">S Y 1.05</code> |
| 3 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.235</code> | <code dir="ltr">S X 0.80</code> | <code dir="ltr">S Y 0.85</code> |
| 4 | <code dir="ltr">0.135</code> | <code dir="ltr">0.017</code> | <code dir="ltr">0.340</code> | <code dir="ltr">S X 0.90</code> | <code dir="ltr">S Y 0.97</code> |
| 5 | <code dir="ltr">0.135</code> | <code dir="ltr">0.015</code> | <code dir="ltr">0.450</code> | <code dir="ltr">S X 1.09</code> | <code dir="ltr">S Y 1.13</code> |
| 6 | <code dir="ltr">0.135</code> | <code dir="ltr">0.008</code> | <code dir="ltr">0.530</code> | <code dir="ltr">S X 1.09</code> | <code dir="ltr">S Y 1.11</code> |
| 7 | <code dir="ltr">0.135</code> | <code dir="ltr">0.005</code> | <code dir="ltr">0.585</code> | <code dir="ltr">S X 0.93</code> | <code dir="ltr">S Y 0.97</code> |

**درع الركبة:** <code dir="ltr">Shift+A &gt; Mesh &gt; Circle</code>، والأضلاع 6، و Fill Type = **Triangle Fan**. حرّك النقاط لهذي الأماكن من <code dir="ltr">N &gt; Item &gt; Global</code>:

| النقطة | <code dir="ltr">X, Y, Z</code> |
|---|---|
| فوق | <code dir="ltr">0.135, -0.156, 0.785</code> |
| يمين ويسار فوق | <code dir="ltr">0.247, -0.050, 0.688</code> و <code dir="ltr">0.023, -0.050, 0.688</code> |
| يمين ويسار تحت | <code dir="ltr">0.219, -0.092, 0.560</code> و <code dir="ltr">0.051, -0.092, 0.560</code> |
| تحت | <code dir="ltr">0.135, -0.120, 0.470</code> |
| النص (بارزة لقدام) | <code dir="ltr">0.135, -0.174, 0.650</code> |

**الجناحين:** حدد الحافة الجانبية (بين فوق وتحت)، واضغط <code dir="ltr">E</code> لورا. حط النقطتين الجديدة على <code dir="ltr">0.251, 0.030, 0.705</code> و <code dir="ltr">0.247, 0.026, 0.632</code>. الجهة الثانية: <code dir="ltr">0.019</code> و <code dir="ltr">0.023</code> على X، والباقي نفسه.

بعدها أضف **Modifier Properties (أيقونة المفتاح) > Add Modifier > Generate > Solidify**، والسماكة <code dir="ltr">0.018</code>.

### 5.6 الجزمة <code dir="ltr">Boot.L</code>: مكعب

![خطوات الجزمة](m1r/steps/steps_boot.jpg)

1. <code dir="ltr">Shift+A &gt; Mesh &gt; Cube</code>، وخله صندوق طويل على Y.
2. حدد الحافتين الطويلتين من فوق، ثم <code dir="ltr">Ctrl+B</code> عشان الـ Bevel. لازم المقطع يصير زي الصورة 1.
3. <code dir="ltr">Ctrl+R</code> على الطول، 5 قصّات.
4. حط كل مقطع في مكانه من الجدول، وعدّل العرض والارتفاع. كل المقاطع في النص عند <code dir="ltr">X = 0.135</code>.

| المقطع (من الأصابع للكعب) | مكانه على Y | العرض الكامل | الارتفاع |
|---|---|---|---|
| 1 | <code dir="ltr">-0.268</code> | <code dir="ltr">0.184</code> | <code dir="ltr">0.080</code> |
| 2 | <code dir="ltr">-0.244</code> | <code dir="ltr">0.232</code> | <code dir="ltr">0.112</code> |
| 3 | <code dir="ltr">-0.165</code> | <code dir="ltr">0.258</code> | <code dir="ltr">0.142</code> |
| 4 | <code dir="ltr">-0.080</code> | <code dir="ltr">0.250</code> | <code dir="ltr">0.164</code> |
| 5 | <code dir="ltr">-0.010</code> | <code dir="ltr">0.224</code> | <code dir="ltr">0.206</code> |
| 6 | <code dir="ltr">0.094</code> | <code dir="ltr">0.212</code> | <code dir="ltr">0.202</code> |
| 7 | <code dir="ltr">0.142</code> | <code dir="ltr">0.176</code> | <code dir="ltr">0.158</code> |

- أسفل الجزمة عند <code dir="ltr">Z = -0.017</code>. يعني نازلة شوي تحت الأرض وهو واقف مستقيم.
- *ليش؟* لما يفتح رجوله، القدم ترتفع. في أول محاولة عندي طارت الجزمة 2 سم فوق الأرض.

### 5.7 الذراع: <code dir="ltr">UpperArm.L</code> و <code dir="ltr">Gauntlet.L</code>

![خطوات الذراع](m1r/steps/steps_arm.jpg)

**العضد**، أسطوانة 10، و 3 قصّات:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.290</code> | <code dir="ltr">S X 0.79</code> | <code dir="ltr">S Y 0.83</code> |
| 2 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.380</code> | <code dir="ltr">S X 0.95</code> | <code dir="ltr">S Y 1.02</code> |
| 3 | <code dir="ltr">0.304</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.480</code> | <code dir="ltr">S X 1.05</code> | <code dir="ltr">S Y 1.11</code> |
| 4 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.580</code> | <code dir="ltr">S X 0.93</code> | <code dir="ltr">S Y 1.00</code> |
| 5 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.630</code> | <code dir="ltr">S X 0.64</code> | <code dir="ltr">S Y 0.68</code> |

**الساعد**، أسطوانة 8، و 4 قصّات:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.015</code> | <code dir="ltr">S X 0.80</code> | <code dir="ltr">S Y 0.81</code> |
| 2 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.042</code> | <code dir="ltr">S X 0.81</code> | <code dir="ltr">S Y 0.82</code> |
| 3 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.078</code> | <code dir="ltr">S X 0.68</code> | <code dir="ltr">S Y 0.71</code> |
| 4 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.170</code> | <code dir="ltr">S X 0.82</code> | <code dir="ltr">S Y 0.85</code> |
| 5 | <code dir="ltr">0.303</code> | <code dir="ltr">0.039</code> | <code dir="ltr">1.265</code> | <code dir="ltr">S X 1.11</code> | <code dir="ltr">S Y 1.15</code> |
| 6 | <code dir="ltr">0.306</code> | <code dir="ltr">0.041</code> | <code dir="ltr">1.318</code> | <code dir="ltr">S X 1.02</code> | <code dir="ltr">S Y 1.07</code> |

- **رأس الكوع:** حدد أعلى 3 نقاط من برّا في آخر حلقة. ارفع الوسطى <code dir="ltr">G Z 0.07</code>، واللي جنبها <code dir="ltr">G Z 0.035</code>. وحرّك الثلاث <code dir="ltr">G X 0.008</code> لبرّا.
- الذراع هنا **أنحف من v5 بحوالي 9%**، وهذا مقصود: "عريض بس نبيل".

### 5.8 اليد <code dir="ltr">Hand.L</code>

![خطوات اليد](m1r/steps/steps_hand.jpg)

**1. الكف**، أسطوانة 8، وقصّتين:

| الحلقة (من الأسفل) | Median X | Median Y | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.303</code> | <code dir="ltr">0.035</code> | <code dir="ltr">0.873</code> | <code dir="ltr">S X 0.34</code> | <code dir="ltr">S Y 0.75</code> |
| 2 | <code dir="ltr">0.303</code> | <code dir="ltr">0.035</code> | <code dir="ltr">0.924</code> | <code dir="ltr">S X 0.39</code> | <code dir="ltr">S Y 0.77</code> |
| 3 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.000</code> | <code dir="ltr">S X 0.41</code> | <code dir="ltr">S Y 0.55</code> |
| 4 | <code dir="ltr">0.300</code> | <code dir="ltr">0.035</code> | <code dir="ltr">1.028</code> | <code dir="ltr">S X 0.39</code> | <code dir="ltr">S Y 0.50</code> |

**2. الأصابع:** مكعبات، وكل إصبع 3 قطع بطول <code dir="ltr">0.055</code> ثم <code dir="ltr">0.044</code> ثم <code dir="ltr">0.036</code>، والعرض <code dir="ltr">0.036</code>.

- يبدأ كل إصبع من <code dir="ltr">X = 0.306</code> و <code dir="ltr">Z = 0.876</code>، وأماكنها على Y هي <code dir="ltr">-0.022</code> و <code dir="ltr">0.016</code> و <code dir="ltr">0.054</code> و <code dir="ltr">0.092</code>.
- اثنِ القطع باتجاه الكف (الكف يناظر الفخذ): 12 درجة، ثم 20، ثم 16.

**3. الإبهام:** قطعتين من قدام الكف (جهة <code dir="ltr">-Y</code>). الأولى من <code dir="ltr">0.283, -0.027, 0.959</code> إلى <code dir="ltr">0.237, -0.051, 0.909</code>، والثانية تكمل إلى <code dir="ltr">0.220, -0.045, 0.856</code>. العرض 4 سم.

**4. القبضة:** <code dir="ltr">Shift+D</code> لليد، وسمّها <code dir="ltr">HandFist.L</code>، واثنِ الأصابع 62 ثم 82 ثم 60 درجة. خلها مخفية (<code dir="ltr">H</code>) لين نحتاج السيف.

### 5.9 درع الكتف: <code dir="ltr">PauldronTop.L</code> و <code dir="ltr">PauldronLow.L</code>

![خطوات درع الكتف](m1r/steps/steps_pauldron.jpg)

الفكرة: صفائح تطلع من الرقبة وتميل لبرّا، مو كورة على الكتف.

**القطعة العليا <code dir="ltr">PauldronTop.L</code>:**
1. أسطوانة Vertices = <code dir="ltr">16</code>، و Radius = <code dir="ltr">0.1</code>، و Cap Fill Type = **Nothing**، ومن <code dir="ltr">F9</code> خل Rotation Y = <code dir="ltr">90</code>. بعدها <code dir="ltr">Ctrl+A &gt; Rotation</code>. كذا هي نايمة على X.
2. <code dir="ltr">Ctrl+R</code>، 3 قصّات. صار عندك 5 حلقات.
3. من <code dir="ltr">Numpad 3</code> و <code dir="ltr">Alt+Z</code> حدد النص السفلي بـ <code dir="ltr">B</code>، **بدون** صفّين النقاط اللي على خط النص. احفظه: **Object Data Properties > Vertex Groups > +** ثم **Assign**. بنمسحه بعدين.
4. شكّل كل حلقة كاملة من الجدول. الترتيب مهم: المكان، ثم <code dir="ltr">S Y</code>، ثم <code dir="ltr">S Z</code>، وآخر شي الميلان <code dir="ltr">R Y</code>.

| الحلقة (من جهة الرقبة) | Median X | Median Y | Median Z | العمق | الارتفاع | الميلان |
|---|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.158</code> | <code dir="ltr">0.022</code> | <code dir="ltr">1.622</code> | <code dir="ltr">S Y 1.80</code> | <code dir="ltr">S Z 1.82</code> | <code dir="ltr">R Y 31</code> |
| 2 | <code dir="ltr">0.215</code> | <code dir="ltr">0.024</code> | <code dir="ltr">1.600</code> | <code dir="ltr">S Y 1.98</code> | <code dir="ltr">S Z 2.12</code> | <code dir="ltr">R Y 38</code> |
| 3 | <code dir="ltr">0.300</code> | <code dir="ltr">0.026</code> | <code dir="ltr">1.580</code> | <code dir="ltr">S Y 2.07</code> | <code dir="ltr">S Z 1.72</code> | <code dir="ltr">R Y 47</code> |
| 4 | <code dir="ltr">0.372</code> | <code dir="ltr">0.028</code> | <code dir="ltr">1.566</code> | <code dir="ltr">S Y 2.12</code> | <code dir="ltr">S Z 1.24</code> | <code dir="ltr">R Y 72</code> |
| 5 | <code dir="ltr">0.408</code> | <code dir="ltr">0.028</code> | <code dir="ltr">1.548</code> | <code dir="ltr">S Y 2.16</code> | <code dir="ltr">S Z 1.12</code> | <code dir="ltr">R Y 80</code> |

5. الحين امسح النص السفلي: <code dir="ltr">Alt+A</code>، ثم **Select** من نفس مكان الـ Vertex Group، ثم <code dir="ltr">X &gt; Vertices</code>. الباقي زي الصورة 3.
6. Solidify <code dir="ltr">0.014</code>.

- *ليش نمسح في الآخر؟* لو مسحته قبل، مركز الحلقة يتغير، والأرقام تطلع غلط. الصورة 2 توضح لك بس أي نص يبقى.

**القطعة السفلى <code dir="ltr">PauldronLow.L</code>:** نفس الطريقة، بس قصّتين (4 حلقات)، و Solidify <code dir="ltr">0.012</code>:

| الحلقة (من جهة الرقبة) | Median X | Median Y | Median Z | العمق | الارتفاع | الميلان |
|---|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.300</code> | <code dir="ltr">0.030</code> | <code dir="ltr">1.585</code> | <code dir="ltr">S Y 1.60</code> | <code dir="ltr">S Z 1.30</code> | <code dir="ltr">R Y 62</code> |
| 2 | <code dir="ltr">0.315</code> | <code dir="ltr">0.030</code> | <code dir="ltr">1.560</code> | <code dir="ltr">S Y 1.70</code> | <code dir="ltr">S Z 1.50</code> | <code dir="ltr">R Y 92</code> |
| 3 | <code dir="ltr">0.318</code> | <code dir="ltr">0.030</code> | <code dir="ltr">1.535</code> | <code dir="ltr">S Y 1.76</code> | <code dir="ltr">S Z 1.83</code> | <code dir="ltr">R Y 109</code> |
| 4 | <code dir="ltr">0.318</code> | <code dir="ltr">0.030</code> | <code dir="ltr">1.514</code> | <code dir="ltr">S Y 1.80</code> | <code dir="ltr">S Z 1.95</code> | <code dir="ltr">R Y 113</code> |

**تأكد:** من قدام، الخط ينزل من الرقبة لبرّا وينتهي بطرف واضح. لو مالت لجوا، اكتب الميلان بالسالب.

### 5.10 الحزام <code dir="ltr">Belt</code> والتنورة المعدنية <code dir="ltr">Tasset</code>

![خطوات الحزام](m1r/steps/steps_belt.jpg)

**الحزام:**
1. أسطوانة Vertices = <code dir="ltr">24</code>، و Cap Fill Type = **Nothing**، بدون قصّات.
2. الحلقة العليا: Z = <code dir="ltr">1.275</code> و <code dir="ltr">S X 1.74</code> و <code dir="ltr">S Y 1.58</code>. السفلى: Z = <code dir="ltr">1.210</code> و <code dir="ltr">S X 1.82</code> و <code dir="ltr">S Y 1.68</code>. مركزهم Y = <code dir="ltr">-0.028</code>.
3. مع Proportional Editing نزّل النقطة الأمامية العليا <code dir="ltr">G Z -0.055</code>، والسفلى <code dir="ltr">G Z -0.095</code>، عشان يطلع حرف V.
4. Solidify <code dir="ltr">0.012</code>.

**التنورة اليسار: ثلاث صفائح فوق بعض.** كل وحدة بنفس الخطوات:
1. أسطوانة 24 بدون أغطية، وقصّة وحدة. الحلقة العليا <code dir="ltr">S X 1.80</code> و <code dir="ltr">S Y 1.66</code>، ومركزها Y = <code dir="ltr">-0.026</code>. باقي الأرقام من الجدول، والمركز Y = <code dir="ltr">-0.022</code>.
2. من <code dir="ltr">Numpad 7</code> امسح كل الأوجه، وخل 7 أعمدة على جهة يساره: تبدأ بعد نص البطن بعمودين تقريباً، وتنتهي خلف الفخذ.
3. شكّل الحافة السفلى زي ورقة شجر: الطرف الأمامي عالي، والرأس (بعد 60% من المشوار) هو أنزل نقطة، والطرف الخلفي يرتفع شوي.
4. قرّب الطرف الأمامي السفلي للجسم، ثم Solidify <code dir="ltr">0.012</code>.

| الصفيحة | فوق <code dir="ltr">Z</code> | الحلقة الوسطى | الحلقة السفلى | أمام <code dir="ltr">Z</code> | الرأس <code dir="ltr">Z</code> | خلف <code dir="ltr">Z</code> |
|---|---|---|---|---|---|---|
| <code dir="ltr">TassetLow.L</code> | <code dir="ltr">1.195</code> | <code dir="ltr">S X 2.48</code>، <code dir="ltr">S Y 2.01</code> | <code dir="ltr">S X 3.15</code>، <code dir="ltr">S Y 2.35</code> | <code dir="ltr">1.120</code> | <code dir="ltr">0.872</code> | <code dir="ltr">1.010</code> |
| <code dir="ltr">TassetMid.L</code> | <code dir="ltr">1.215</code> | <code dir="ltr">S X 2.41</code>، <code dir="ltr">S Y 1.98</code> | <code dir="ltr">S X 3.02</code>، <code dir="ltr">S Y 2.30</code> | <code dir="ltr">1.150</code> | <code dir="ltr">1.000</code> | <code dir="ltr">1.095</code> |
| <code dir="ltr">TassetTop.L</code> | <code dir="ltr">1.235</code> | <code dir="ltr">S X 2.19</code>، <code dir="ltr">S Y 1.90</code> | <code dir="ltr">S X 2.58</code>، <code dir="ltr">S Y 2.14</code> | <code dir="ltr">1.185</code> | <code dir="ltr">1.118</code> | <code dir="ltr">1.160</code> |

**صفيحتين الوسط (بدل القماش الأزرق):** كل وحدة Plane بـ 7 نقاط: صفّين من 3 نقاط، ورأس تحت.

| | <code dir="ltr">FrontTop</code> | <code dir="ltr">FrontLow</code> |
|---|---|---|
| الصف الأعلى، الطرفين | <code dir="ltr">±0.092, -0.196, 1.165</code> | <code dir="ltr">±0.074, -0.196, 1.080</code> |
| الصف الأعلى، النص | <code dir="ltr">0, -0.210, 1.165</code> | <code dir="ltr">0, -0.210, 1.080</code> |
| الصف الأسفل، الطرفين | <code dir="ltr">±0.080, -0.212, 1.090</code> | <code dir="ltr">±0.076, -0.212, 0.965</code> |
| الصف الأسفل، النص | <code dir="ltr">0, -0.226, 1.090</code> | <code dir="ltr">0, -0.226, 0.965</code> |
| الرأس | <code dir="ltr">0, -0.242, 0.965</code> | <code dir="ltr">0, -0.226, 0.845</code> |

Solidify <code dir="ltr">0.012</code> لكل وحدة.

### 5.11 الوشاح <code dir="ltr">Scarf</code>

![خطوات الوشاح](m1r/steps/steps_scarf.jpg)

ثلاث حلقات: <code dir="ltr">Shift+A &gt; Mesh &gt; Torus</code>، ومن <code dir="ltr">F9</code> خل Major Segments = <code dir="ltr">20</code> و Minor Segments = <code dir="ltr">8</code>.

| الحلقة | Major / Minor Radius | Scale Y | Location | نزّل المقدمة | المؤخرة | سماكة المقدمة |
|---|---|---|---|---|---|---|
| فوق | <code dir="ltr">0.128</code> / <code dir="ltr">0.036</code> | <code dir="ltr">1.11</code> | <code dir="ltr">0, -0.012, 1.822</code> | <code dir="ltr">G Z -0.118</code> | <code dir="ltr">G Z 0.020</code> | <code dir="ltr">0.024</code> |
| النص | <code dir="ltr">0.166</code> / <code dir="ltr">0.038</code> | <code dir="ltr">0.98</code> | <code dir="ltr">0, 0, 1.790</code> | <code dir="ltr">G Z -0.122</code> | <code dir="ltr">G Z 0.002</code> | <code dir="ltr">0.026</code> |
| تحت | <code dir="ltr">0.192</code> / <code dir="ltr">0.036</code> | <code dir="ltr">0.94</code> | <code dir="ltr">0, 0.010, 1.752</code> | <code dir="ltr">G Z -0.116</code> | <code dir="ltr">G Z -0.010</code> | <code dir="ltr">0.026</code> |

- نزّل المقدمة ومعها Proportional Editing، عشان يصير V ناعم.
- **نحّف المقدمة:** حدد الحلقة الصغيرة اللي قدام، ثم <code dir="ltr">Alt+S</code> لين توصل للسماكة اللي في الجدول.
- *ليش؟* في النسخة الأولى كان الوشاح سميك من قدام وغطّى أسفل القناع.
- دمجهم: حدد الثلاثة ثم <code dir="ltr">Ctrl+J</code>.

### 5.12 القرون <code dir="ltr">Antler.L</code>

![خطوات القرون](m1r/steps/steps_antler.jpg)

1. <code dir="ltr">Shift+A &gt; Curve &gt; Bezier</code>، ثم <code dir="ltr">Tab</code>. زيد نقاط بـ <code dir="ltr">E</code> لين يكون العدد مثل الجدول.
2. حدد كل نقطة واكتب مكانها من <code dir="ltr">N &gt; Item &gt; Global</code>.
3. <code dir="ltr">A</code> لتحديد الكل، ثم <code dir="ltr">V &gt; Automatic</code> عشان الانحناء يصير ناعم.
4. من اليمين **Object Data Properties** (أيقونة المنحنى) **> Geometry > Bevel > Round**: اكتب Depth من الجدول، و Resolution = <code dir="ltr">1</code>، وفعّل **Fill Caps**. وفوق عند **Shape** خل Resolution Preview U = <code dir="ltr">3</code>.
5. **التنحيف:** حدد كل نقطة واكتب **Radius** من <code dir="ltr">N &gt; Item</code>. أو استخدم <code dir="ltr">Alt+S</code> بالماوس.
6. بعد ما تخلص الخمسة: <code dir="ltr">Ctrl+J</code>، ثم **Object > Convert > Mesh**.

| المنحنى | Bevel Depth | النقاط بالترتيب <code dir="ltr">X, Y, Z</code> وبعدها Radius |
|---|---|---|
| الفرع الأساسي (beam) | <code dir="ltr">0.0260</code> | <code dir="ltr">0.043, -0.059, 1.982</code> ← <code dir="ltr">1.00</code><br><code dir="ltr">0.088, -0.016, 2.036</code> ← <code dir="ltr">0.87</code><br><code dir="ltr">0.151, 0.040, 2.071</code> ← <code dir="ltr">0.73</code><br><code dir="ltr">0.223, 0.112, 2.079</code> ← <code dir="ltr">0.60</code><br><code dir="ltr">0.272, 0.175, 2.114</code> ← <code dir="ltr">0.46</code><br><code dir="ltr">0.287, 0.199, 2.154</code> ← <code dir="ltr">0.33</code><br><code dir="ltr">0.256, 0.193, 2.194</code> ← <code dir="ltr">0.19</code> |
| الفرع العلوي | <code dir="ltr">0.0205</code> | <code dir="ltr">0.178, 0.072, 2.074</code> ← <code dir="ltr">1.00</code><br><code dir="ltr">0.212, 0.132, 2.135</code> ← <code dir="ltr">0.84</code><br><code dir="ltr">0.223, 0.164, 2.206</code> ← <code dir="ltr">0.65</code><br><code dir="ltr">0.201, 0.139, 2.262</code> ← <code dir="ltr">0.45</code><br><code dir="ltr">0.145, 0.084, 2.299</code> ← <code dir="ltr">0.24</code> |
| الفرع الأوسط | <code dir="ltr">0.0185</code> | <code dir="ltr">0.148, 0.038, 2.071</code> ← <code dir="ltr">1.00</code><br><code dir="ltr">0.178, 0.067, 2.132</code> ← <code dir="ltr">0.78</code><br><code dir="ltr">0.164, 0.056, 2.195</code> ← <code dir="ltr">0.53</code><br><code dir="ltr">0.112, 0.005, 2.233</code> ← <code dir="ltr">0.27</code> |
| الفرع الداخلي | <code dir="ltr">0.0160</code> | <code dir="ltr">0.097, -0.008, 2.042</code> ← <code dir="ltr">1.00</code><br><code dir="ltr">0.116, 0.005, 2.087</code> ← <code dir="ltr">0.79</code><br><code dir="ltr">0.112, -0.011, 2.135</code> ← <code dir="ltr">0.56</code><br><code dir="ltr">0.081, -0.040, 2.167</code> ← <code dir="ltr">0.31</code> |
| النتوء السفلي | <code dir="ltr">0.0130</code> | <code dir="ltr">0.123, 0.016, 2.058</code> ← <code dir="ltr">1.00</code><br><code dir="ltr">0.151, 0.040, 2.047</code> ← <code dir="ltr">0.69</code><br><code dir="ltr">0.178, 0.064, 2.036</code> ← <code dir="ltr">0.35</code> |

**تكبيرها 10%:** هذي الأرقام بحجم v5، والتكبير مرة وحدة بس. بعد التحويل لـ Mesh:
1. <code dir="ltr">Shift+S &gt; Cursor to World Origin</code>، ثم من <code dir="ltr">N &gt; View &gt; 3D Cursor</code> اكتب الموقع <code dir="ltr">0.043, -0.059, 1.982</code> (جذر القرن).
2. من فوق خل **Pivot Point** = **3D Cursor**.
3. <code dir="ltr">S 1.1</code>. كذا القرن يكبر وجذره يبقى مكانه.
4. الخوذة صارت أكبر، فحرّك القرن مع جذره: <code dir="ltr">G X 0.005</code>، ثم <code dir="ltr">G Y -0.001</code>، ثم <code dir="ltr">G Z -0.005</code>.
5. **رجّع Pivot Point إلى Median Point**، وإلا كل شيء بعده بيتكبر من مكان غلط.

![القرنين](m1r/steps/steps_antler_pair.jpg)

**درس من اللعبة:** الأطراف كانت 0.6 سم، والحين 1.1 سم، يعني بكسل واحد تقريباً على الشاشة. صارت أوضح، بس للحين تتقطع أحياناً. في الموديل النهائي جرّب 1.8 سم، وخل الرأس مدبب.

### 5.13 الكيب <code dir="ltr">Cape</code>

![خطوات الكيب](m1r/steps/steps_cape.jpg)

عندي الشبكة 40 × 13 وجه، وهذا **ثقيل زيادة**. لك أسهل وأخف: نص أسطوانة.

1. أسطوانة Vertices = <code dir="ltr">32</code>، و Cap Fill Type = **Nothing**، و 4 قصّات.
2. شكّل الحلقات **قبل** ما تمسح النص. Median X = <code dir="ltr">0</code> و Median Y = <code dir="ltr">0.02</code> للكل:

| الحلقة (من الأعلى) | Median Z | اكتب للعرض | اكتب للعمق |
|---|---|---|---|
| 1 | <code dir="ltr">1.70</code> | <code dir="ltr">S X 2.39</code> | <code dir="ltr">S Y 1.80</code> |
| 2 | <code dir="ltr">1.43</code> | <code dir="ltr">S X 2.72</code> | <code dir="ltr">S Y 2.33</code> |
| 3 | <code dir="ltr">1.16</code> | <code dir="ltr">S X 3.24</code> | <code dir="ltr">S Y 2.79</code> |
| 4 | <code dir="ltr">0.89</code> | <code dir="ltr">S X 3.86</code> | <code dir="ltr">S Y 3.22</code> |
| 5 | <code dir="ltr">0.62</code> | <code dir="ltr">S X 4.56</code> | <code dir="ltr">S Y 3.64</code> |
| 6 | <code dir="ltr">0.34</code> | <code dir="ltr">S X 5.33</code> | <code dir="ltr">S Y 4.05</code> |

3. من <code dir="ltr">Numpad 7</code> امسح النص الأمامي (جهة <code dir="ltr">-Y</code>).
   - *ليش بعد التشكيل؟* لو مسحته قبل، مركز الحلقة يتغير و <code dir="ltr">S</code> يخرّب المكان.
   - الحافة العليا تغطي الظهر بس: قرّب طرفيها العلويين لين <code dir="ltr">±0.21, 0.10</code>، عشان ما تدخل تحت درع الكتف.
4. **الطيات:** حدد عمود وخلِّ عمود، وحركهم <code dir="ltr">G Y 0.02</code> من تحت بس.
5. **التمزق:** من <code dir="ltr">Numpad 1</code> حرّك نقاط الحافة السفلى فوق وتحت بشكل غير منتظم، بين 2 و 15 سم. خلّ أطوال القطع مختلفة.
6. Solidify <code dir="ltr">0.008</code>.

**لوحة الظهر <code dir="ltr">BackPlate</code>:** ابدأ بـ Grid فيه 4 أعمدة وصفّين، وزِد رأس تحت:

| الصف | الطرفين | النص (بارز لورا) |
|---|---|---|
| فوق | <code dir="ltr">±0.175, 0.191, 1.695</code> | <code dir="ltr">0, 0.242, 1.695</code> |
| النص | <code dir="ltr">±0.178, 0.203, 1.610</code> | <code dir="ltr">0, 0.258, 1.610</code> |
| تحت | <code dir="ltr">±0.095, 0.252, 1.500</code> | <code dir="ltr">0, 0.281, 1.500</code> |
| الرأس | | <code dir="ltr">0, 0.298, 1.385</code> |

العمودين الباقيين في نص المسافة. Solidify <code dir="ltr">0.012</code>.

**شعار الظهر <code dir="ltr">BackEmblem</code>:** نفس V الصدر، بهذي الارتفاعات. حطه ورا الظهر عند <code dir="ltr">Y = 0.45</code>، و Shrinkwrap على <code dir="ltr">BackPlate</code> بنفس الإعدادات، بس اختر **Negative** بدل Positive:

| مكان العمود <code dir="ltr">X</code> | فوق <code dir="ltr">Z</code> | تحت <code dir="ltr">Z</code> |
|---|---|---|
| <code dir="ltr">0</code> | <code dir="ltr">1.572</code> | <code dir="ltr">1.500</code> |
| <code dir="ltr">±0.045</code> | <code dir="ltr">1.600</code> | <code dir="ltr">1.556</code> |
| <code dir="ltr">±0.085</code> | <code dir="ltr">1.626</code> | <code dir="ltr">1.606</code> |
| <code dir="ltr">±0.118</code> | <code dir="ltr">1.648</code> | <code dir="ltr">1.642</code> |

### 5.14 السيف: <code dir="ltr">SwordBlade</code> و <code dir="ltr">SwordGuard</code> و <code dir="ltr">SwordGrip</code>

![خطوات السيف](m1r/steps/steps_sword.jpg)

ابنِه **عند نقطة الصفر** ورأسه لفوق. نقطة الصفر هي نص قبضة اليد اليمين.

**النصل:** أسطوانة Vertices = <code dir="ltr">6</code>، ومن <code dir="ltr">F9</code> خل Rotation Z = <code dir="ltr">90</code>. بعدها <code dir="ltr">Ctrl+A &gt; Rotation</code>، ثم 4 قصّات:

| الحلقة | Median Z | العرض الكامل | السماكة الكاملة | اكتب للعرض | اكتب للسماكة |
|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.105</code> | 10.0 سم | 4.0 سم | <code dir="ltr">S X 0.50</code> | <code dir="ltr">S Y 0.23</code> |
| 2 | <code dir="ltr">0.135</code> | 16.4 سم | 4.4 سم | <code dir="ltr">S X 0.82</code> | <code dir="ltr">S Y 0.25</code> |
| 3 | <code dir="ltr">0.220</code> | 15.2 سم | 4.2 سم | <code dir="ltr">S X 0.76</code> | <code dir="ltr">S Y 0.24</code> |
| 4 | <code dir="ltr">0.840</code> | 16.8 سم | 3.4 سم | <code dir="ltr">S X 0.84</code> | <code dir="ltr">S Y 0.20</code> |
| 5 | <code dir="ltr">0.900</code> | 18.0 سم | 3.2 سم | <code dir="ltr">S X 0.90</code> | <code dir="ltr">S Y 0.18</code> |
| 6 | <code dir="ltr">1.085</code> | 0.8 سم | 0.6 سم | <code dir="ltr">S X 0.04</code> | <code dir="ltr">S Y 0.03</code> |

- بعد ما تخلص: حدد الأعمدة الأربعة اللي في النص (مو الحدّين) ثم <code dir="ltr">S X 1.48</code>. كذا يصير الحدّ الذهبي ضيق.
- **الواقي:** مكعب عرضه <code dir="ltr">0.33</code>، ونصه سميك وأطرافه رفيعة ومنحنية لجهة النصل، عند <code dir="ltr">Z = 0.100</code>.
- **المقبض:** أسطوانة 8، نصف قطرها <code dir="ltr">0.021</code>، من <code dir="ltr">Z = -0.255</code> إلى <code dir="ltr">0.100</code>.
- *ليش المقبض أطول؟* اليد كبرت، ولازم اليدين تدخل جنب بعض في الهجوم.
- **الكرة تحت:** أسطوانة 8 صغيرة، نصف قطرها <code dir="ltr">0.03</code>، من <code dir="ltr">Z = -0.307</code> إلى <code dir="ltr">-0.248</code>.

<a id="s6"></a>

## 6. الجهة الثانية (Mirror)

لكل القطع اللي تنتهي بـ <code dir="ltr">.L</code>:

1. تأكد إن عندك Empty عند نقطة الصفر: <code dir="ltr">Shift+A &gt; Empty &gt; Arrows</code>، والموقع <code dir="ltr">0, 0, 0</code>، وسمّه <code dir="ltr">root</code>.
2. حدد القطعة. لو عليها Solidify، طبّقه أول: السهم الصغير جنب اسم الـ Modifier **> Apply**.
3. **Add Modifier > Generate > Mirror**. المحور **X**، و **Mirror Object** = <code dir="ltr">root</code>.
4. طبّقه: **Apply**.
5. <code dir="ltr">Tab</code>، ثم من <code dir="ltr">Numpad 1</code> و <code dir="ltr">Alt+Z</code> حدد كل اللي على جهة <code dir="ltr">-X</code> بـ <code dir="ltr">B</code>، ثم <code dir="ltr">P &gt; Selection</code>.
6. سمّ الجديدة بـ <code dir="ltr">.R</code>.

**ليش مو <code dir="ltr">Ctrl+M</code>؟** لأنه يعطيك Scale بالسالب، وبعدها الأوجه تنقلب في Godot وتطلع القطعة سوداء أو مقلوبة. هذي أشهر غلطة في هذي الخطوة.

**تأكد:** كل قطعة في <code dir="ltr">N &gt; Item</code> عندها Scale = <code dir="ltr">1, 1, 1</code>.

<a id="s7"></a>

## 7. المفاصل المؤقتة (Empties)

ما نحتاج Armature الحين. كل مفصل = Empty، والقطع تتبعه.

![أماكن المفاصل](m1r/steps/pivots.jpg)

1. لكل صف: <code dir="ltr">Shift+A &gt; Empty &gt; Arrows</code>، واكتب الموقع والاسم. من Object Data Properties خل Size = <code dir="ltr">0.08</code>.
2. اليمين: نفس الأرقام، بس **X بالسالب**، والاسم <code dir="ltr">.R</code>.
3. الربط: حدد **الابن أول**، ثم <code dir="ltr">Shift</code> + كليك على **الأب**، ثم <code dir="ltr">Ctrl+P &gt; Object (Keep Transform)</code>.
4. اربط الـ Empties ببعض أول، وبعدها القطع بالـ Empties.

| Empty | Parent (الأب) | الموقع <code dir="ltr">X, Y, Z</code> | القطع اللي تنربط فيه |
|---|---|---|---|
| <code dir="ltr">root</code> | <code dir="ltr">—</code> | <code dir="ltr">0.000, 0.000, 0.000</code> | — |
| <code dir="ltr">hips</code> | <code dir="ltr">root</code> | <code dir="ltr">0.000, 0.000, 0.970</code> | Pelvis, Belt |
| <code dir="ltr">spine</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.000, 0.010, 1.160</code> | Waist |
| <code dir="ltr">chest</code> | <code dir="ltr">spine</code> | <code dir="ltr">0.000, 0.010, 1.330</code> | Chest, BreastPlate, Emblem, Scarf, Cape, BackPlate, BackEmblem |
| <code dir="ltr">neck</code> | <code dir="ltr">chest</code> | <code dir="ltr">0.000, 0.000, 1.700</code> | Neck |
| <code dir="ltr">head</code> | <code dir="ltr">neck</code> | <code dir="ltr">0.000, -0.045, 1.800</code> | Helmet, Eyes, Antlers |
| <code dir="ltr">clavicle.L</code> | <code dir="ltr">chest</code> | <code dir="ltr">0.100, 0.020, 1.620</code> | — |
| <code dir="ltr">pad.L</code> | <code dir="ltr">clavicle.L</code> | <code dir="ltr">0.300, 0.035, 1.580</code> | PauldronTop, PauldronLow |
| <code dir="ltr">shoulder.L</code> | <code dir="ltr">clavicle.L</code> | <code dir="ltr">0.300, 0.035, 1.580</code> | UpperArm |
| <code dir="ltr">elbow.L</code> | <code dir="ltr">shoulder.L</code> | <code dir="ltr">0.300, 0.035, 1.300</code> | Gauntlet |
| <code dir="ltr">wrist.L</code> | <code dir="ltr">elbow.L</code> | <code dir="ltr">0.300, 0.035, 1.000</code> | Hand |
| <code dir="ltr">apron</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.000, -0.160, 1.170</code> | FrontTop, FrontLow |
| <code dir="ltr">tasset.L</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.165, -0.020, 1.170</code> | TassetTop, TassetMid, TassetLow |
| <code dir="ltr">hip.L</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.135, 0.005, 0.970</code> | Thigh |
| <code dir="ltr">knee.L</code> | <code dir="ltr">hip.L</code> | <code dir="ltr">0.135, 0.005, 0.605</code> | Greave, KneePlate |
| <code dir="ltr">ankle.L</code> | <code dir="ltr">knee.L</code> | <code dir="ltr">0.135, 0.005, 0.113</code> | Boot |
| <code dir="ltr">sword</code> | <code dir="ltr">root</code> | <code dir="ltr">0.000, 0.000, 0.000</code> | Blade, Guard, Grip |

**تأكد:** دوّر <code dir="ltr">shoulder.L</code> بـ <code dir="ltr">R X -45</code>. لازم الذراع كلها تروح لقدام: العضد والساعد واليد. درع الكتف ما يتحرك، لأنه على <code dir="ltr">pad.L</code>. بعدها <code dir="ltr">Alt+R</code> عشان ترجع للصفر.

**ثلاث دروس طلعت من التجربة:**
- **درع الكتف** يتبع 70% من دوران العضد على الأقل. لو أقل، العضد يخترقه.
- **التنورة** تتبع حوالي 55% من دوران الفخذ. لو كانت ثابتة على الحوض، تدخل 9 سم في الفخذ وهو راكع.
- **صفيحتين الوسط** (<code dir="ltr">apron</code>) تتبع 45% من الفخذ الأعلى، عشان ما يخترقها وهو راكع.

<a id="s8"></a>

## 8. تجربة الوضعيات

الهدف مو أنيميشن. الهدف تكتشف وين القطع تتصادم **قبل** ما تتعب على التفاصيل.

**الطريقة:**
1. حدد كل الـ Empties، ثم <code dir="ltr">Alt+R</code> عشان تبدأ من الصفر.
2. اكتب الأرقام في <code dir="ltr">N &gt; Item &gt; Rotation</code> (النظام XYZ Euler). الجدول فيه <code dir="ltr">X, Y, Z</code> بالدرجات.
3. حرّك <code dir="ltr">hips</code> لمكانه المكتوب.
4. للسيف: أخفِ اليد المفتوحة، وأظهر القبضة، واكتب موقع ودوران <code dir="ltr">sword</code>.
5. لحفظ كل وضعية: حدد كل الـ Empties، روح لفريم جديد، واضغط <code dir="ltr">K &gt; Location & Rotation</code>.

جربت هذي الأرقام المقرّبة: أكبر فرق عن الوضعية الأصلية 1.1 سم.

**وضعيات السيف:** ابدأ بـ <code dir="ltr">relaxed</code>، وقفته المرتاحة جنب إيكو:

- الوزن على رجله اليمين، واليسار قدام شوي ومرتاحة.
- الكوع مثني شوي، ورأس السيف على الأرض، فالأرض تشيل وزنه.
- الرأس مايل لجهة إيكو.

![الوقفة المرتاحة](m1r/06_relaxed_vs_ready.jpg)

| Empty | relaxed | ready | two_hand_guard | overhead_wide | swing_end |
|---|---|---|---|---|---|
| <code dir="ltr">hips</code> | <code dir="ltr">0, -3, 8</code> | 0 | 0 | 0 | <code dir="ltr">8, 0, 0</code> |
| <code dir="ltr">apron</code> | <code dir="ltr">-9, 0, 0</code> | <code dir="ltr">-2, 0, 0</code> | <code dir="ltr">-11, 0, 0</code> | <code dir="ltr">-11, 0, 0</code> | <code dir="ltr">-21, 0, 0</code> |
| <code dir="ltr">spine</code> | <code dir="ltr">-1, 3, -3</code> | 0 | <code dir="ltr">4, 0, -5</code> | <code dir="ltr">-6, 0, 0</code> | <code dir="ltr">12, 0, 6</code> |
| <code dir="ltr">chest</code> | <code dir="ltr">-2, 2, -7</code> | <code dir="ltr">0, 0, -8</code> | <code dir="ltr">2, 0, -5</code> | <code dir="ltr">-8, 0, 0</code> | <code dir="ltr">10, 0, 8</code> |
| <code dir="ltr">neck</code> | <code dir="ltr">2, 0, 0</code> | 0 | 0 | 0 | 0 |
| <code dir="ltr">head</code> | <code dir="ltr">5, -3, 24</code> | <code dir="ltr">-6, 0, 8</code> | <code dir="ltr">-4, 0, 8</code> | <code dir="ltr">-4, 0, 0</code> | <code dir="ltr">-8, 0, -8</code> |
| <code dir="ltr">clavicle.R</code> | <code dir="ltr">0, -3, 0</code> | 0 | 0 | <code dir="ltr">0, 16, 0</code> | 0 |
| <code dir="ltr">shoulder.R</code> | <code dir="ltr">34, 10, 22</code> | <code dir="ltr">35, 17, 27</code> | <code dir="ltr">-8, 48, 77</code> | <code dir="ltr">-137, 58, -52</code> | <code dir="ltr">-21, 49, 45</code> |
| <code dir="ltr">pad.R</code> | <code dir="ltr">24, 1, 0</code> | <code dir="ltr">22, 7, 1</code> | <code dir="ltr">-21, -1, 0</code> | <code dir="ltr">-66, 2, -2</code> | <code dir="ltr">-24, 3, -1</code> |
| <code dir="ltr">elbow.R</code> | <code dir="ltr">-38, 0, 0</code> | <code dir="ltr">-42, 0, 0</code> | <code dir="ltr">-54, 0, 0</code> | <code dir="ltr">-40, 0, 0</code> | <code dir="ltr">-46, 0, 0</code> |
| <code dir="ltr">wrist.R</code> | <code dir="ltr">32, 0, -16</code> | <code dir="ltr">24, 0, -18</code> | <code dir="ltr">0, 0, -66</code> | <code dir="ltr">0, -1, -97</code> | <code dir="ltr">30, -1, -118</code> |
| <code dir="ltr">clavicle.L</code> | 0 | 0 | 0 | <code dir="ltr">0, -16, 0</code> | 0 |
| <code dir="ltr">shoulder.L</code> | <code dir="ltr">2, -15, 0</code> | <code dir="ltr">0, -17, 0</code> | <code dir="ltr">-3, -25, -64</code> | <code dir="ltr">-120, -70, 33</code> | <code dir="ltr">-3, -49, -82</code> |
| <code dir="ltr">pad.L</code> | <code dir="ltr">1, 3, 0</code> | <code dir="ltr">0, 1, 0</code> | <code dir="ltr">-5, 0, 0</code> | <code dir="ltr">-57, 1, -1</code> | <code dir="ltr">-21, -1, 0</code> |
| <code dir="ltr">elbow.L</code> | <code dir="ltr">-20, 0, 0</code> | <code dir="ltr">-14, 0, 0</code> | <code dir="ltr">-53, 0, 0</code> | <code dir="ltr">-44, 0, 0</code> | <code dir="ltr">-62, 0, 0</code> |
| <code dir="ltr">wrist.L</code> | <code dir="ltr">-4, 4, 0</code> | 0 | <code dir="ltr">0, 0, 57</code> | <code dir="ltr">0, 1, 92</code> | <code dir="ltr">12, 0, 126</code> |
| <code dir="ltr">tasset.R</code> | <code dir="ltr">-10, 3, 0</code> | <code dir="ltr">-3, 3, 0</code> | <code dir="ltr">0, 4, 0</code> | <code dir="ltr">0, 4, 0</code> | <code dir="ltr">-7, 6, 0</code> |
| <code dir="ltr">hip.R</code> | <code dir="ltr">-21, 6, -17</code> | <code dir="ltr">-6, 10, -7</code> | <code dir="ltr">0, 15, -24</code> | <code dir="ltr">2, 16, -24</code> | <code dir="ltr">-18, 16, -22</code> |
| <code dir="ltr">knee.R</code> | <code dir="ltr">41, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">13, 0, 0</code> | <code dir="ltr">15, 0, 0</code> | <code dir="ltr">54, 0, 0</code> |
| <code dir="ltr">ankle.R</code> | <code dir="ltr">-21, -3, -2</code> | <code dir="ltr">-4, -10, -2</code> | <code dir="ltr">-11, -17, -7</code> | <code dir="ltr">-14, -18, -6</code> | <code dir="ltr">-21, -21, 5</code> |
| <code dir="ltr">tasset.L</code> | <code dir="ltr">-9, -3, 0</code> | <code dir="ltr">-3, -3, 0</code> | <code dir="ltr">-13, -2, 0</code> | <code dir="ltr">-14, -2, 0</code> | <code dir="ltr">-25, -2, 1</code> |
| <code dir="ltr">hip.L</code> | <code dir="ltr">-19, -6, 15</code> | <code dir="ltr">-6, -10, 7</code> | <code dir="ltr">-24, -6, 6</code> | <code dir="ltr">-25, -6, 6</code> | <code dir="ltr">-46, -5, 6</code> |
| <code dir="ltr">knee.L</code> | <code dir="ltr">10, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">17, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">30, 0, 0</code> |
| <code dir="ltr">ankle.L</code> | <code dir="ltr">10, 9, 5</code> | <code dir="ltr">-4, 10, 2</code> | <code dir="ltr">7, 6, 0</code> | <code dir="ltr">14, 6, 1</code> | <code dir="ltr">8, 6, 0</code> |
| **موقع** <code dir="ltr">hips</code> | <code dir="ltr">-0.055, 0.010, 0.939</code> | <code dir="ltr">0.000, 0.000, 0.970</code> | <code dir="ltr">0.000, 0.000, 0.946</code> | <code dir="ltr">0.000, 0.000, 0.934</code> | <code dir="ltr">0.000, -0.040, 0.900</code> |
| **موقع** <code dir="ltr">sword</code> | <code dir="ltr">-0.47, 0.11, 0.80</code> | <code dir="ltr">-0.47, 0.17, 0.94</code> | <code dir="ltr">-0.01, -0.39, 1.21</code> | <code dir="ltr">-0.02, -0.33, 1.98</code> | <code dir="ltr">0.02, -0.56, 0.98</code> |
| **دوران** <code dir="ltr">sword</code> | <code dir="ltr">33, 151, -43</code> | <code dir="ltr">53, 148, -30</code> | <code dir="ltr">-6, 33, -90</code> | <code dir="ltr">0, 22, 90</code> | <code dir="ltr">-5, 116, -89</code> |

![وضعيات السيف](m1r/10_poses_sword.jpg)

**وضعيات الجسم:**

| Empty | v5 | a_pose | torso_turn | bend | kneel | downed |
|---|---|---|---|---|---|---|
| <code dir="ltr">hips</code> | 0 | 0 | <code dir="ltr">0, 0, 10</code> | <code dir="ltr">14, 0, 0</code> | <code dir="ltr">16, 0, 0</code> | <code dir="ltr">18, 0, 0</code> |
| <code dir="ltr">apron</code> | <code dir="ltr">-2, 0, 0</code> | <code dir="ltr">-2, 0, 0</code> | <code dir="ltr">-2, 0, 0</code> | <code dir="ltr">-20, 0, 0</code> | <code dir="ltr">-28, 0, 0</code> | <code dir="ltr">-27, 0, 0</code> |
| <code dir="ltr">spine</code> | 0 | 0 | <code dir="ltr">0, 0, 22</code> | <code dir="ltr">13, 0, 0</code> | <code dir="ltr">17, 0, 0</code> | <code dir="ltr">14, 0, 0</code> |
| <code dir="ltr">chest</code> | 0 | 0 | <code dir="ltr">0, 0, 22</code> | <code dir="ltr">12, 0, 0</code> | <code dir="ltr">12, 0, -12</code> | <code dir="ltr">12, 3, 0</code> |
| <code dir="ltr">neck</code> | 0 | 0 | <code dir="ltr">0, 0, 8</code> | <code dir="ltr">4, 0, 0</code> | <code dir="ltr">2, 0, 0</code> | <code dir="ltr">12, 0, 0</code> |
| <code dir="ltr">head</code> | 0 | 0 | <code dir="ltr">0, 0, 18</code> | <code dir="ltr">4, 0, 0</code> | <code dir="ltr">6, 0, 4</code> | <code dir="ltr">18, 0, 0</code> |
| <code dir="ltr">shoulder.R</code> | <code dir="ltr">0, 19, 0</code> | <code dir="ltr">0, 40, 0</code> | <code dir="ltr">0, 24, 0</code> | <code dir="ltr">-34, 20, 0</code> | <code dir="ltr">4, -9, -99</code> | <code dir="ltr">-115, 28, -55</code> |
| <code dir="ltr">pad.R</code> | 0 | <code dir="ltr">0, 15, 0</code> | <code dir="ltr">0, 4, 0</code> | <code dir="ltr">-22, -2, 0</code> | <code dir="ltr">-20, 0, 0</code> | <code dir="ltr">-69, 24, -17</code> |
| <code dir="ltr">elbow.R</code> | <code dir="ltr">-6, 0, 0</code> | 0 | <code dir="ltr">-22, 0, 0</code> | <code dir="ltr">-16, 0, 0</code> | <code dir="ltr">-109, 0, 0</code> | <code dir="ltr">-54, 0, 0</code> |
| <code dir="ltr">wrist.R</code> | 0 | 0 | 0 | 0 | <code dir="ltr">12, -16, -39</code> | <code dir="ltr">1, 0, -67</code> |
| <code dir="ltr">shoulder.L</code> | <code dir="ltr">0, -19, 0</code> | <code dir="ltr">0, -40, 0</code> | <code dir="ltr">0, -24, 0</code> | <code dir="ltr">-88, -57, -7</code> | <code dir="ltr">-69, -68, -1</code> | <code dir="ltr">-44, -12, 0</code> |
| <code dir="ltr">pad.L</code> | 0 | <code dir="ltr">0, -15, 0</code> | <code dir="ltr">0, -4, 0</code> | <code dir="ltr">-50, 13, -6</code> | <code dir="ltr">-45, -8, 3</code> | <code dir="ltr">-29, 7, -2</code> |
| <code dir="ltr">elbow.L</code> | <code dir="ltr">-6, 0, 0</code> | 0 | <code dir="ltr">-22, 0, 0</code> | <code dir="ltr">-5, 0, 0</code> | <code dir="ltr">-18, 0, 0</code> | <code dir="ltr">-24, 0, 0</code> |
| <code dir="ltr">wrist.L</code> | 0 | 0 | 0 | <code dir="ltr">9, -13, 12</code> | <code dir="ltr">3, -16, -6</code> | 0 |
| <code dir="ltr">tasset.R</code> | <code dir="ltr">-3, 3, 0</code> | <code dir="ltr">-3, 3, 0</code> | <code dir="ltr">-3, 3, 0</code> | <code dir="ltr">-19, 3, -1</code> | <code dir="ltr">-14, 1, 0</code> | <code dir="ltr">-33, 4, -1</code> |
| <code dir="ltr">hip.R</code> | <code dir="ltr">-6, 10, -7</code> | <code dir="ltr">-6, 10, -7</code> | <code dir="ltr">-6, 10, -7</code> | <code dir="ltr">-35, 6, -13</code> | <code dir="ltr">-26, 5, 0</code> | <code dir="ltr">-61, 12, -8</code> |
| <code dir="ltr">knee.R</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">38, 0, 0</code> | <code dir="ltr">113, 0, 0</code> | <code dir="ltr">124, 0, 0</code> |
| <code dir="ltr">ankle.R</code> | <code dir="ltr">-4, -10, -2</code> | <code dir="ltr">-4, -10, -2</code> | <code dir="ltr">-4, -10, -2</code> | <code dir="ltr">-16, -11, -6</code> | <code dir="ltr">-41, -4, 6</code> | <code dir="ltr">80, -4, 14</code> |
| <code dir="ltr">tasset.L</code> | <code dir="ltr">-3, -3, 0</code> | <code dir="ltr">-3, -3, 0</code> | <code dir="ltr">-3, -3, 0</code> | <code dir="ltr">-24, -2, 0</code> | <code dir="ltr">-65, -3, 2</code> | <code dir="ltr">-33, -4, 1</code> |
| <code dir="ltr">hip.L</code> | <code dir="ltr">-6, -10, 7</code> | <code dir="ltr">-6, -10, 7</code> | <code dir="ltr">-6, -10, 7</code> | <code dir="ltr">-44, -4, 7</code> | <code dir="ltr">-118, 0, 7</code> | <code dir="ltr">-61, -12, 8</code> |
| <code dir="ltr">knee.L</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">11, 0, 0</code> | <code dir="ltr">24, 0, 0</code> | <code dir="ltr">98, 0, 0</code> | <code dir="ltr">124, 0, 0</code> |
| <code dir="ltr">ankle.L</code> | <code dir="ltr">-4, 10, 2</code> | <code dir="ltr">-4, 10, 2</code> | <code dir="ltr">-4, 10, 2</code> | <code dir="ltr">6, 6, 3</code> | <code dir="ltr">4, 1, 0</code> | <code dir="ltr">80, 4, -14</code> |
| **موقع** <code dir="ltr">hips</code> | <code dir="ltr">0.000, 0.000, 0.970</code> | <code dir="ltr">0.000, 0.000, 0.970</code> | <code dir="ltr">0.000, 0.000, 0.970</code> | <code dir="ltr">0.000, 0.100, 0.930</code> | <code dir="ltr">0.000, 0.020, 0.545</code> | <code dir="ltr">0.000, 0.200, 0.410</code> |
| **موقع** <code dir="ltr">sword</code> | بدون سيف | بدون سيف | بدون سيف | بدون سيف | <code dir="ltr">-0.68, -0.09, 1.02</code> | <code dir="ltr">-0.35, -0.73, 1.02</code> |
| **دوران** <code dir="ltr">sword</code> | — | — | — | — | <code dir="ltr">-174, -1, 0</code> | <code dir="ltr">-174, -3, 0</code> |

![وضعيات الجسم](m1r/11_poses_body.jpg)

**الركوع لإنعاش إيكو:** السيف مغروس في الرمل جنبه وبعيد عن رأسها، ويده اليسار تمتد لكريستالتها.

![الركوع لإيكو](m1r/12_kneel_to_echo.jpg)

**الكيب:** عندي تحرّك بمحاكاة قماش بسيطة. عندك بيبقى ثابت مع الصدر، وهذا يكفي هنا. لو تبي تعدله في وضعية، استخدم Proportional Editing على نسخة منه.

**وش تراقب في كل وضعية:**

| السؤال | اللي طلع عندي |
|---|---|
| هل درع الكتف يخترق الصدر؟ | شوي، من 0 إلى 2.8 سم. كان 6 إلى 8 |
| هل درع الكتف يخترق الوشاح؟ | من 0 إلى 2.5 سم. كان 3 إلى 4 |
| هل الصدر يدخل في الحزام؟ | نعم لما ينحني: 1.6 إلى 3.3 سم. **أسوأ من قبل**، لأن الحزام صار أعلى. ينحل في المرحلة 2 |
| هل القرون تلمس الدرع أو السيف؟ | لا. أقرب مسافة للسيف 13 سم |
| هل الذراع توصل وهي مثنية شوي؟ | في <code dir="ltr">bend</code> و <code dir="ltr">kneel</code> مستقيمة تقريباً. ما فيه مجال زيادة |
| هل المعصم مثني زيادة؟ | لا. <code dir="ltr">ready</code> صار 24 درجة بدل 48، و <code dir="ltr">downed</code> صار 1 بدل 47. الحد المريح 35 |
| هل الجزمة تطلع من الكيب؟ | لا، انحلت. الكيب الحين ينفرش وراها |

### درس الـ Edge Loops (للمراحل الجاية)

![حلقات المفصل](m1/steps/joint_loops.jpg)

- **1** حلقة وحدة: المفصل ينهار.
- **2** حلقتين: الزاوية تنقص.
- **3** ثلاث: يحافظ على السماكة. هذا المطلوب في اللعبة.
- **4** خمس: دائري وناعم. استخدمه بس لو المفصل ما زال يقرص.

<a id="s9"></a>

## 9. اختبار الـ Silhouette وكاميرا اللعبة

**كاميرا اللعبة:**
1. <code dir="ltr">Shift+A &gt; Camera</code>. الموقع <code dir="ltr">0, -8, 9</code>، والدوران <code dir="ltr">45, 0, 0</code>.
2. من **Object Data Properties** (أيقونة الكاميرا): Type = **Orthographic**.
3. **Orthographic Scale** = <code dir="ltr">24.9</code> يعطيك نفس حجمه في اللعبة على شاشة 1080p. استخدم <code dir="ltr">4</code> عشان تشوفه من قريب.
4. <code dir="ltr">Numpad 0</code> عشان تشوف من الكاميرا.
5. لف <code dir="ltr">root</code> على Z بـ 45 درجة كل مرة، وشوف 8 اتجاهات.

**الأسود على أبيض:**
1. من فوق يمين الـ Viewport، اختر **Solid**، وافتح السهم الصغير جنبه.
2. Lighting = **Flat**، و Color = **Single** ولونه أسود، و Background = **Viewport** ولونه أبيض.
3. من Overlays أطفئ كل شيء (<code dir="ltr">Shift+Alt+Z</code>).

![النتيجة](m1r/04_silhouettes_game_camera.jpg)

**اسأل نفسك في كل اتجاه:** هل أعرف إنه الحارس؟ وين القرون؟ وين الأكتاف؟ وين السيف؟ وين الكيب؟

**اللي طلع عندي:** الأكتاف واضحة دايم. القناع صار أوضح من قدام في الإضاءة، بس في الأسود الكامل الرأس للحين قريب من الوشاح. وفي اتجاهين مايلين قرن واحد يصير زي الشوكة.

**قارنه بإيكو:** في ملف **منفصل** اعمل **File > Import > glTF** لـ <code dir="ltr">assets/models/characters/final/echo.glb</code>، وخل Scale = <code dir="ltr">1.3</code> وارفعها <code dir="ltr">Z = 0.2</code>. لا تحفظها داخل ملف الحارس.

<a id="s10"></a>

## 10. فحص النظافة

كرر هذا بعد كل قطعتين أو ثلاث، مو في النهاية:

| الفحص | الطريقة | النتيجة المطلوبة |
|---|---|---|
| نقاط مكررة | Edit Mode، <code dir="ltr">A</code>، ثم <code dir="ltr">M &gt; By Distance</code> | <code dir="ltr">Removed 0 vertices</code> |
| حواف غلط | نقاط، ثم **Select > All by Trait > Non Manifold** | بس الحواف المفتوحة المقصودة |
| نقاط سايبة | **Select > All by Trait > Loose Geometry** | ولا شيء |
| أوجه بأكثر من 4 أضلاع | **Select > All by Trait > Faces by Sides**، الرقم <code dir="ltr">4</code>، والنوع **Greater Than** | بس أغطية الأسطوانات |
| اتجاه الأوجه | **Overlays > Face Orientation** | كله أزرق من برّا |
| أوجه مقلوبة (أحمر) | <code dir="ltr">A</code> ثم <code dir="ltr">Shift+N</code> | يصير أزرق |
| Scale | <code dir="ltr">N &gt; Item</code> | <code dir="ltr">1, 1, 1</code>، وإلا <code dir="ltr">Ctrl+A &gt; Scale</code> |

**المثلثات:** عندي 9,108. لو طلع عندك بين 6,000 و 10,000 فأنت تمام. هذا مو من ميزانية الـ 16,000، لأن الـ Blockout للقياس فقط.

![الشبكة](m1r/14_wireframe.jpg)

<a id="s11"></a>

## 11. أخطاء شائعة وحلولها

| المشكلة | السبب | الحل |
|---|---|---|
| <code dir="ltr">S X</code> يعطي حجم غلط | القطعة عليها Scale من قبل | <code dir="ltr">Ctrl+A &gt; Scale</code> |
| <code dir="ltr">S</code> يكبّر من مكان بعيد | Pivot Point على 3D Cursor | رجّعه Median Point |
| Loop Cut ما يشتغل | فيه وجه مو رباعي في الطريق | ابدأه على جهة ثانية، أو امسح الغطاء |
| حددت نقاط قدام بس | X-Ray مقفل | <code dir="ltr">Alt+Z</code> ثم حدد من جديد |
| شيء بعيد تحرك مع النقطة | Proportional Editing شغّال | اضغط <code dir="ltr">O</code> |
| القطعة نطّت لما ربطتها | ربط عادي بدون Keep Transform | <code dir="ltr">Ctrl+Z</code>، ثم <code dir="ltr">Ctrl+P &gt; Object (Keep Transform)</code> |
| الأب والابن معكوسين | ترتيب التحديد غلط | الأب **آخر** واحد تحدده |
| السماكة طلعت لجوا | Offset في Solidify | خله <code dir="ltr">1</code> لبرّا، و <code dir="ltr">-1</code> لجوا |
| أوجه سوداء | Normals مقلوبة | <code dir="ltr">A</code> ثم <code dir="ltr">Shift+N</code> |
| الشكل حلو من قدام وغلط من الجنب | اشتغلت من منظر واحد | بدّل بين <code dir="ltr">Numpad 1</code> و <code dir="ltr">3</code> بعد كل حلقة |
| ضاعت القطعة | مخفية أو في Local View | <code dir="ltr">Alt+H</code>، أو <code dir="ltr">/</code> |

<a id="s12"></a>

## 12. قائمة التسليم

- [ ] ارتفاع الخوذة 2.02 متر بدون القرون
- [ ] الشكل يطابق v5 من قدام والجنب، والفرق بسيط
- [ ] كل الأسماء صح، وكل Scale = 1
- [ ] فحص النظافة كامل
- [ ] 8 اتجاهات أسود على أبيض
- [ ] V ذهبي على الصدر والظهر، كتلة بسيطة بس
- [ ] وقفة مرتاحة جنب إيكو
- [ ] 6 وضعيات على الأقل، ومكتوب عندك وين التصادم
- [ ] نسخة محفوظة باسم مختلف: **File > Save Copy**، مثل <code dir="ltr">guardian_m1.blend</code>

**لا تبدأ التفاصيل قبل ما تعتمد الحجم.** أي تعديل على النسب الحين ياخذ دقيقة. بعد الدروع ياخذ يوم.

</div>
