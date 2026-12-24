<div dir="rtl">

# دليل المرحلة 2: دروع الحارس بيدك

الدروع أصعب جزء في الموديل، بس كلها **وصفة وحدة تتكرر**. أتقنها على صفيحة تدريب، وبعدها كل قطعة شكل جديد بنفس الخطوات.

> **للتعلّم فقط.** لا تعمل Append أو Copy من ملف الدراسة. موديل اللعبة النهائي لازم يكون من يدك.

> **فيه نسخة أحدث.** بعد هذا الدليل صار تحسين لشكل الدروع: [دليل التحسين](guide_ar_m2_refined.md). تعلّم **الوصفة والأدوات والفحص** من هنا، وخذ **شكل القطع وأرقامها ومفاصل الحوض** من هناك.

**قبل ما تبدأ:** افتح ملفك من المرحلة 1 واحفظه باسم جديد، مثلاً <code dir="ltr">guardian_m2.blend</code>. لا تشتغل فوق النسخة القديمة.

**الصور:** رندر لخطوات البناء من نفس الزاوية، مو لقطات من الواجهة، لأن Blender عندي يشتغل بدون نافذة. اسم كل قائمة ومكانها مكتوب.

**الألوان في الصور:** البرتقالي حافة **Sharp** أو قطعة جديدة. الأزرق الفاتح حافة عليها **Bevel Weight**.

**الأرقام:** مكان كل نقطة في [ملحق الأرقام](guide_ar_m2_numbers.md). هنا بس الأرقام اللي تحتاجها عشان تفهم.

## المحتوى

1. [الفكرة: صفيحة وجسم مرن](#s1)
2. [الأدوات: وين كل شيء](#s2)
3. [الوصفة على صفيحة تدريب](#s3)
4. [تجهيز الملف](#s4)
5. [الجسم المرن](#s5)
6. [الجذع](#s6)
7. [الحزام والتنورة](#s7)
8. [درع الكتف](#s8)
9. [الذراع](#s9)
10. [الرجل](#s10)
11. [الجهة اليمين](#s11)
12. [مفاصل الصفائح](#s12)
13. [اختبار الحركة](#s13)
14. [اختبار الضوء](#s14)
15. [فحص النظافة](#s15)
16. [أخطاء شائعة وكيف ترجع منها](#s16)
17. [قائمة التسليم](#s17)

<a id="s1"></a>

## 1. الفكرة: صفيحة وجسم مرن

- **المعدن ما ينثني.** كل صفيحة قطعة صلبة، تدور حول مفصلها بس.
- **الجسم اللي تحت ينثني.** هو اللي ياخذ الـ Edge Loops عند المفاصل. لا تحط حلقات مفصل على الصفائح.
- **الصفائح تنزلق تحت بعض.** التداخل هنا مقصود. لو شلته كله، تطلع فراغات غريبة لما يتحرك.

ثلاث قواعد لكل صفيحة:

1. **الحافة المخفية** تدخل تحت الصفيحة اللي فوقها 2 إلى 4 سم.
2. **الحافة الظاهرة** لها Lip، يعني شفة بارزة شوي. هي اللي تمسك الضوء.
3. **الـ Bevel للحواف الظاهرة بس.** الباقي يضيّع مثلثات.

<a id="s2"></a>

## 2. الأدوات: وين كل شيء

| الأداة | المكان | الاختصار |
|---|---|---|
| Loop Cut | Edit Mode | <code dir="ltr">Ctrl+R</code> |
| قصّة موازية للحافة | وأنت تحرك الـ Loop Cut | <code dir="ltr">E</code> (Even)، و <code dir="ltr">F</code> يقلب الجهة |
| تحريك حافة على السطح | Edit Mode | <code dir="ltr">G</code> ثم <code dir="ltr">G</code> |
| دفع لبرّا أو لجوا | Edit Mode | <code dir="ltr">Alt+S</code> |
| Extrude | Edit Mode | <code dir="ltr">E</code> |
| تحديد حلقة | وضع الحواف <code dir="ltr">2</code> | <code dir="ltr">Alt</code> + كليك |
| Mark Sharp | قائمة **Edge** في وضع الحواف | <code dir="ltr">Ctrl+E</code> ثم **Mark Sharp** |
| Bevel Weight | <code dir="ltr">N &gt; Item</code>، خانة **Mean Bevel Weight** | <code dir="ltr">Ctrl+E</code> ثم **Edge Bevel Weight** |
| دمج نقاط | Edit Mode | <code dir="ltr">M</code> |
| فصل جزء لقطعة جديدة | Edit Mode | <code dir="ltr">P &gt; Selection</code> |
| Shade Smooth | كليك يمين في Object Mode | — |
| تطبيق الـ Scale | Object Mode | <code dir="ltr">Ctrl+A &gt; Scale</code> |
| تعديل اتجاه الأوجه | Edit Mode، بعد <code dir="ltr">A</code> | <code dir="ltr">Shift+N</code> |
| قطع المنظر عشان تشوف من جوا | أي وضع | <code dir="ltr">Alt+B</code> واسحب. ومرة ثانية يرجع |
| Modifiers | من اليمين، أيقونة المفتاح الأزرق **> Add Modifier** | — |
| Constraints للمفاصل | من اليمين، **Object Constraints** | — |

**أماكن الـ Modifiers:** Mirror و Solidify و Bevel تحت **Generate**. و Weighted Normal تحت **Normals**. و Shrinkwrap تحت **Deform**.

**مهم:** قائمة **Edge** غير قائمة الـ Bevel. الأمر <code dir="ltr">Ctrl+B</code> يقص Bevel حقيقي في الشبكة، وحنا ما نبيه هنا. نبي الـ **Modifier**، عشان تقدر تغيّره بعدين.

<a id="s3"></a>

## 3. الوصفة على صفيحة تدريب

**لا تبدأ بالصدر.** سوِّ هذي الصفيحة أول، وكررها لين تصير سهلة.

![الوصفة على صفيحة](m2/steps/modifiers.jpg)

**1. الشبكة المفتوحة** (الصورة 1)
- <code dir="ltr">Shift+A &gt; Mesh &gt; Grid</code>، ومن <code dir="ltr">F9</code>: X Subdivisions = <code dir="ltr">4</code>، و Y Subdivisions = <code dir="ltr">2</code>، و Size = <code dir="ltr">0.2</code>.
- <code dir="ltr">R X 90</code> ثم <code dir="ltr">Ctrl+A &gt; Rotation</code>. كذا الصفيحة واقفة وتناظرك.
- اثنِها: حرّك الأعمدة الجانبية لورا، زي قطعة من أسطوانة.
- هذا **السطح الخارجي بس**. ما فيه سماكة للحين.

**2. الـ Lip** (الصورة 2)
- <code dir="ltr">Ctrl+R</code> قريب من الحافة السفلى، كليك، ثم اضغط <code dir="ltr">E</code> وبعدها <code dir="ltr">F</code> لو لزم. القصّة تصير موازية للحافة.
- خل المسافة <code dir="ltr">1.8</code> سم تقريباً.
- حدد الحافة السفلى (<code dir="ltr">Alt</code> + كليك) ثم <code dir="ltr">Alt+S</code> واكتب <code dir="ltr">0.006</code>. الحافة تطلع لبرّا 6 ملم.
- حدد القصّة الجديدة ثم <code dir="ltr">Ctrl+E &gt; Mark Sharp</code>.
- *ليش Sharp؟* بدونها الضوء يذوب بين السطحين، وما يطلع خط واضح.

**3. نعومة السطح**
- Object Mode، كليك يمين ثم **Shade Smooth**.
- **لا تستخدم Shade Auto Smooth على الصفائح.** هو يحدد الحواف بالزاوية، وحنا نبي نختارها بيدنا. خله للجسم المرن بس.

**4. Solidify** (الصورتين 3 و 4)

| الخانة | القيمة | ليش |
|---|---|---|
| Thickness | <code dir="ltr">0.010 m</code> | سنتيمتر واحد |
| Offset | <code dir="ltr">-1</code> | السماكة لجوا، والشكل الخارجي ما يتغير |
| Even Thickness | مفعّل | نفس السماكة عند الزوايا |
| Rim > Fill | مفعّل | يقفل الأطراف |
| Rim > Only Rim | حسب القطعة | تحت |

**Only Rim أو كامل؟** ناظر الصفيحة من ورا:

![من الداخل](m2/steps/inside.jpg)

- **1 = Only Rim:** إطار بس، بدون سطح داخلي. أخف بكثير.
- **2 = كامل:** فيه سطح داخلي.
- استخدم **الكامل** لثلاث قطع بس: درع الكتف، ودرع الركبة، ودرع الساعد. هذي اللي ينشاف داخلها لما يتحرك.
- الباقي **Only Rim**. جربتها من 8 اتجاهات في كل الوضعيات، والداخل ما يبان تقريباً.

**5. Bevel** (الصورتين 5 و 6)
- حدد الحواف اللي **تنشاف** بس: الحافة السفلى والجوانب. مو الحافة المخفية.
- <code dir="ltr">N &gt; Item &gt; Mean Bevel Weight</code> = <code dir="ltr">1</code>. الحواف تصير زرقاء.
- أضف Bevel Modifier:

| الخانة | القيمة |
|---|---|
| Amount | <code dir="ltr">0.0035 m</code> |
| Segments | <code dir="ltr">2</code> |
| Limit Method | **Weight** |
| Geometry > Clamp Overlap | مفعّل |

- *ليش Weight مو Angle؟* جربت Angle: القطعة الوحدة صارت 208 إلى 278 مثلث، بدل 52 إلى 116.

**6. Weighted Normal**
- Weight = <code dir="ltr">50</code>، و **Keep Sharp** مفعّل.
- *وش يسوي؟* يخلي الأوجه الكبيرة تبان مسطحة، والـ Bevel الصغير هو اللي ينحني. هذا سر شكل المعدن.

**الترتيب دايم كذا، من فوق لتحت:**

<code dir="ltr">Mirror &gt; Solidify &gt; Bevel &gt; Weighted Normal</code>

لو الترتيب غلط، اسحب الـ Modifier من النقاط اللي على يمين اسمه. **ولا تطبّق (Apply) شيء.** خلها حية طول المرحلة.

**نقطة تأكد قبل ما تكمل:**
- [ ] الخط بين السطح والـ Lip حاد وواضح
- [ ] السماكة لجوا
- [ ] تقدر تعيدها كلها بدون ما ترجع للدليل

### نفس الوصفة على درع الصدر

![وصفة الصدر](m2/steps/recipe.jpg)

1. شبكة مسطحة، النص اليسار بس.
2. تتشكل على الصدر.
3. الـ Lip وخط النص، وكلها Sharp.
4. Mirror.
5. Solidify، والحواف الظاهرة عليها Bevel Weight.
6. النتيجة.

**إعدادات Mirror لقطع النص:** Axis = **X**، و **Clipping** مفعّل، و **Merge** مفعّل بقيمة <code dir="ltr">0.0005 m</code>. ونقاط خط النص لازم تكون على <code dir="ltr">X = 0</code> بالضبط: حددها ثم <code dir="ltr">S X 0</code> والـ Pivot على 3D Cursor في الصفر، أو اكتب <code dir="ltr">0</code> في <code dir="ltr">N &gt; Item</code>.

<a id="s4"></a>

## 4. تجهيز الملف

1. سوِّ Collection جديد اسمه <code dir="ltr">Armor_M2</code>، وكل الجديد يروح فيه.
2. **خل القديم ولا تمسحه.** <code dir="ltr">Chest</code> نحتاجه نلصّق عليه، و <code dir="ltr">UpperArm</code> و <code dir="ltr">Thigh</code> نحتاجهم في اختبار الحركة. أخفِ الباقي بـ <code dir="ltr">H</code>.
3. **لا تلمس:** الخوذة، والعيون، والقرون، واليدين، والسيف.
4. **قبل ما تبني أي قطعة:** Scale = <code dir="ltr">1, 1, 1</code>.

**ترتيب العمل:** الجسم المرن، ثم الجذع، ثم الحوض، ثم الكتف، ثم الذراع، ثم الرجل. دايم من **الأقرب للجسم إلى الأبعد**، لأن كل صفيحة تجلس فوق اللي قبلها.

### الوشاح: تصحيح صغير أول

![الوشاح](m2/01_scarf_three_versions.jpg)

النسخة المحسّنة طلع وشاحها ثلاث V فوق بعض، كأنه درع. القماش لازم **يكسر** تناظر الدرع:

- خلّه 4 طيات: ياقة، ووسط، وخارجية، وطيّة **مايلة** تعبر من قدام.
- أنزل نقطة في كل طيّة تكون في مكان **مختلف**، مو كلها في النص.
- جهة يساره أنزل من اليمين بـ 2 إلى 4 سم.
- غيّر السماكة على طول الطيّة. نصف قطرها بين 2.5 و 5 سم.
- نزّل القدام بس، عشان الذقن والقناع يبقون واضحين.
- الجوانب ترتاح فوق درع الكتف، بدون فراغ.

الوشاح النهائي في المرحلة 5. هذا يكفي الحين.

<a id="s5"></a>

## 5. الجسم المرن

ثلاث قطع: <code dir="ltr">BodyTorso</code> (أسطوانة 12)، و <code dir="ltr">BodyArm.L</code> (أسطوانة 8)، و <code dir="ltr">BodyLeg.L</code> (أسطوانة 10). الطريقة هي نفسها "أسطوانة وحلقات" من المرحلة 1، والأرقام في [الملحق](guide_ar_m2_numbers.md).

![حلقات المفصل](m2/steps/joint_loops.jpg)

1. الذراع مستقيمة.
2. **ثلاث حلقات** عند الكوع: وحدة على المفصل، ووحدة فوقه بـ 4.5 سم، ووحدة تحته بـ 4.5 سم.
3. لما ينثني، الحلقات تنفتح زي المروحة. الزاوية ما تنهار.
4. درع الكوع يغطي المفصل.

- كل مفصل ياخذ 3 حلقات: الكوع، والركبة، ومفصلين في الخصر.
- نصيب كل حلقة من الثني، في المرحلة 7: <code dir="ltr">0.12</code> ثم <code dir="ltr">0.50</code> ثم <code dir="ltr">0.88</code>.
- جهة الأضلاع من العضد خلها أنحف شوي، حوالي 14%، عشان الذراع ترتاح جنب الصفيحة.
- كليك يمين ثم **Shade Auto Smooth**، والزاوية <code dir="ltr">50</code>.
- **لا Solidify ولا Bevel هنا.** الجسم قماش، وأغلبه مغطى.

**جرّبها بنفسك:** انسخ الذراع، وحط الـ 3D Cursor على الكوع <code dir="ltr">0.300, 0.035, 1.300</code>، و Pivot Point = 3D Cursor. لف الحلقات اللي تحت الكوع <code dir="ltr">R X -90</code>، والحلقة السفلى من المفصل <code dir="ltr">-79</code>، والوسطى <code dir="ltr">-45</code>، والعليا <code dir="ltr">-11</code>. بتشوف الصورة 3.

<a id="s6"></a>

## 6. الجذع

![ترتيب الجذع](m2/steps/torso_order.jpg)

الترتيب: الجسم، ثم <code dir="ltr">WaistLower</code>، ثم <code dir="ltr">WaistUpper</code>، ثم <code dir="ltr">FlankPlate</code>، ثم <code dir="ltr">BreastPlate</code>، ثم الحزام والشعار.

### 6.1 صفيحتين الخصر <code dir="ltr">WaistLower</code> و <code dir="ltr">WaistUpper</code>

![صفيحة الخصر](m2/steps/lame.jpg)

*ليش صفيحتين؟* صفيحة وحدة كانت تدخل في الحزام 4 سم لما ينحني. صفيحتين تتقاسم الثني، وكل وحدة تدور شوي.

1. أسطوانة مفتوحة، وخذ منها النص اليسار: 5 أوجه عرض، و 2 ارتفاع. (<code dir="ltr">WaistLower</code>: 5 في 1.)
2. ادفع خط النص لقدام 6 ملم، وانزل القدام 1.2 سم.
3. Lip تحت: <code dir="ltr">1.2</code> سم، ولبرّا <code dir="ltr">3</code> ملم. خط النص والـ Lip كلها Sharp.
4. Mirror.
5. Bevel Weight على الحافة السفلى بس، ثم بقية الوصفة.

<code dir="ltr">WaistLower</code> حوافها كلها مخفية، فما تحتاج Lip ولا Bevel. وفّر المثلثات.

### 6.2 الصفيحة الجانبية <code dir="ltr">FlankPlate.L</code>

![الصفيحة الجانبية](m2/steps/flank.jpg)

1. قطعة أسطوانة: 6 أوجه عرض، و 2 ارتفاع. من قدام لين ورا تحت الإبط.
2. الحافة العليا ترتفع لين تحت الإبط (الرأس)، وتدخل **3 سم تحت** درع الصدر من قدام. الحافة السفلى مستوية تقريباً على <code dir="ltr">Z = 1.36</code>.
3. Lip تحت: <code dir="ltr">1.4</code> سم، و <code dir="ltr">4</code> ملم.
4. Bevel Weight على السفلى بس.

**تأكد:** ما فيه فراغ بينها وبين درع الصدر من أي زاوية.

### 6.3 درع الصدر <code dir="ltr">BreastPlate</code>

الصورة فوق في الوصفة.

1. Grid، النص اليسار: 4 أوجه عرض و 3 ارتفاع. اتبع نفس طريقة المرحلة 1: ارسمه من قدام، وبعدها لصّقه.
2. الحافة العليا عند <code dir="ltr">Z = 1.648</code> تحت الوشاح. الحافة السفلى V طويل:

| <code dir="ltr">X</code> | <code dir="ltr">0</code> | <code dir="ltr">0.045</code> | <code dir="ltr">0.095</code> | <code dir="ltr">0.145</code> | <code dir="ltr">0.188</code> |
|---|---|---|---|---|---|
| <code dir="ltr">Z</code> | <code dir="ltr">1.332</code> | <code dir="ltr">1.356</code> | <code dir="ltr">1.390</code> | <code dir="ltr">1.436</code> | <code dir="ltr">1.522</code> |

3. **Shrinkwrap** على <code dir="ltr">Chest</code>، بنفس إعدادات المرحلة 1 (Project، محور Y، Positive، Above Surface)، بس Offset = <code dir="ltr">0.020</code>. ثم **Apply**.
4. خط النص لازم يبرز لقدام <code dir="ltr">1.3</code> سم عن انحناء الصدر، واللي جنبه <code dir="ltr">0.4</code> سم. الـ <code dir="ltr">Chest</code> القديم فيه حافة صغيرة أصلاً، فكمّل الفرق بس، والرقم النهائي في الملحق. خط النص Sharp.
5. Lip: <code dir="ltr">1.8</code> سم و <code dir="ltr">6</code> ملم. وبعدها الوصفة. Bevel على الحافة السفلى والجانبية.

*ليش خط النص بارز؟* يصير عندك سطحين، وكل سطح يمسك ضوء مختلف. هذا اللي يخلي الصدر يبان معدن.

### 6.4 الشعار <code dir="ltr">Emblem</code>

![الشعار](m2/steps/emblem.jpg)

1. Plane: 4 أوجه عرض و 2 ارتفاع، للنص اليسار.
2. شكّله ذراع وحدة من V. سميك في النص (<code dir="ltr">5.9</code> سم)، ويروح لرأس حاد عند <code dir="ltr">X = 0.126</code>.
3. الحلقة الوسطى ادفعها لبرّا <code dir="ltr">9</code> ملم، وتقل لين الصفر عند الطرف. وخلها Sharp.
4. Mirror.
5. لصّقه على الدرع، ومرتفع عنه <code dir="ltr">1</code> ملم.

- Solidify = <code dir="ltr">0.004</code> مع Only Rim، وبدون Bevel. الحد الوسطي يكفي يمسك الضوء.
- *ليش أنحف؟* الشعار القديم كان عريض زي أنبوب. v5 طرفه حاد وأنيق.

### 6.5 درع الظهر <code dir="ltr">BackPlate</code>

![درع الظهر](m2/steps/backplate.jpg)

1. Grid للنص: 3 أوجه عرض و 4 ارتفاع. يجلس **فوق** الكيب.
2. ضيّقه من تحت لين رأس عند <code dir="ltr">Z = 1.385</code>.
3. Mirror، وخط النص بارز لورا <code dir="ltr">2</code> سم و Sharp.
4. Bevel Weight على الجوانب والرأس.
5. <code dir="ltr">BackEmblem</code>: نفس طريقة شعار الصدر، وأصغر شوي.

**الرأس لا تخليه نقطة وحدة.** خل عرضه 5 ملم من كل جهة. الرأس الحاد مرة يطلع نقاط مكررة بعد الـ Bevel.

<a id="s7"></a>

## 7. الحزام والتنورة

![ترتيب الحوض](m2/steps/hips_order.jpg)

الترتيب من جوا لبرّا: <code dir="ltr">FrontLow</code> و <code dir="ltr">TassetLow</code>، ثم <code dir="ltr">TassetMid</code>، ثم <code dir="ltr">FrontTop</code> و <code dir="ltr">TassetTop</code>، وآخر شيء الحزام فوق الكل.

### 7.1 الحزام <code dir="ltr">Belt</code>

![الحزام](m2/steps/belt.jpg)

1. أسطوانة مفتوحة، النص اليسار: 6 أوجه عرض، و 2 ارتفاع.
2. نزّل القدام على شكل V: من فوق <code dir="ltr">1.262</code>، ومن تحت <code dir="ltr">1.124</code>. ومن ورا: <code dir="ltr">1.313</code> و <code dir="ltr">1.242</code>.
3. **حافتين Lip:** فوق <code dir="ltr">1.4</code> سم و <code dir="ltr">3</code> ملم، وتحت <code dir="ltr">1.6</code> سم و <code dir="ltr">4</code> ملم. وخط النص Sharp.
4. Mirror.
5. Bevel Weight على الحافة السفلى بس، لأن العليا تحت الصفائح.

**لا تنقص عمود.** جربت أوفّر عمود، والتنورة صارت تطلع من الحزام 0.8 إلى 1.2 سم.

### 7.2 التنورة: <code dir="ltr">TassetTop.L</code> و <code dir="ltr">TassetMid.L</code> و <code dir="ltr">TassetLow.L</code>

![صفيحة التنورة](m2/steps/tasset.jpg)

1. قطعة أسطوانة: 5 أوجه عرض و 2 ارتفاع. تبدأ بعد نص البطن بشوي، وتلف حوالي 108 درجة.
2. اسحب الحافة السفلى زي **ورقة شجر**: الرأس عند 60% من العرض. الصف الأوسط ادفعه لبرّا <code dir="ltr">1.6</code> سم، عشان الصفيحة تنتفخ.
3. Lip: <code dir="ltr">1.8</code> سم و <code dir="ltr">6</code> ملم.
4. Bevel Weight على السفلى بس.
5. النتيجة.

| الصفيحة | فوق <code dir="ltr">Z</code> | الرأس <code dir="ltr">Z</code> |
|---|---|---|
| <code dir="ltr">TassetTop.L</code> | <code dir="ltr">1.258</code> | <code dir="ltr">1.116</code> |
| <code dir="ltr">TassetMid.L</code> | <code dir="ltr">1.202</code> | <code dir="ltr">1.000</code> |
| <code dir="ltr">TassetLow.L</code> | <code dir="ltr">1.130</code> | <code dir="ltr">0.872</code> |

- **انتبه من الحافة الأمامية:** خلها منحنية لبرّا، مو خط مستقيم. المستقيمة تطلع V ثاني، وتصير زي شرايح رفيعة.
- عند الرأس، كل صفيحة تدخل تحت اللي فوقها 8 إلى 13 سم. هذا اللي يخليها تنزلق بدون فراغ.

### 7.3 صفائح الوسط <code dir="ltr">FrontTop</code> و <code dir="ltr">FrontLow</code>

![صفائح الوسط](m2/steps/front.jpg)

1. Plane للنص: وجه واحد عرض و 3 ارتفاع.
2. وسّعها عند الصف الثاني، وبعدها ضيّقها لرأس. خط النص بارز <code dir="ltr">1.3</code> سم.
3. Mirror، وخط النص Sharp.
4. Bevel Weight على الجوانب والرأس.
5. النتيجة.
6. <code dir="ltr">FrontLow</code> نفس الطريقة، وأطول، وتنزل تحتها.

- عند الرأس: ادمج النقطتين بـ <code dir="ltr">M &gt; At Center</code>.
- <code dir="ltr">FrontLow</code> خل Segments = <code dir="ltr">1</code>، لأن أغلبها مخفي.

<a id="s8"></a>

## 8. درع الكتف

هذي أهم قطعة من كاميرا اللعبة. **خذ وقتك فيها.**

### 8.1 الصفيحة العليا <code dir="ltr">PauldronTop.L</code>

![الصفيحة العليا](m2/steps/pauldron_top.jpg)

1. Grid: 9 أوجه من قدام لورا، و 3 من الرقبة لبرّا.
2. **شكّل الحافتين أول:** الصف 1 عند الرقبة، والصف 4 الحافة الخارجية. من [الملحق](guide_ar_m2_numbers.md).
   - بعدها الصفوف اللي في النص: الصف 2 يطلع لبرّا 48% وينزل 18% بس. والصف 3 يطلع 85% وينزل 58%.
   - *ليش كذا؟* لو وزعتهم بالتساوي يطلع سقف مايل. ولو سويتهم ربع دائرة تطلع كورة. هذا بينهم، وهو اللي يعطي الانسياب.
3. Lip: <code dir="ltr">2.6</code> سم و <code dir="ltr">9</code> ملم، وهو أكبر Lip في الموديل. وخل **الصف 3** Sharp بعد. كذا عندك ثلاث أسطح: القبّة، والنزلة، والـ Lip.
4. Bevel Weight على الحافة السفلى والجانبين.
5. النتيجة.

- Solidify = <code dir="ltr">0.012</code> **كامل** (بدون Only Rim). Bevel = <code dir="ltr">0.0036</code>.
- **لا تكبّر الـ Bevel أكثر من كذا.** الزوايا تصير فيها نقاط مكررة.

### 8.2 الصفيحة السفلى <code dir="ltr">PauldronLow.L</code>

![الصفيحة السفلى](m2/steps/pauldron_low.jpg)

- Grid: 7 في 2، بنفس الطريقة. من برّا، الحافة العليا تدخل تحت الأولى 3 إلى 5 سم.
- Lip: <code dir="ltr">2.4</code> سم و <code dir="ltr">8</code> ملم. Solidify = <code dir="ltr">0.011</code> كامل. Bevel = <code dir="ltr">0.004</code>.

**تأكد:**
- [ ] من قدام: الخط ينزل من الرقبة لبرّا بدون دائرة
- [ ] من فوق (<code dir="ltr">Numpad 7</code>): الشكل زي جناح، مو كورة
- [ ] العرض الكامل للكتفين حوالي <code dir="ltr">1.04</code> متر

<a id="s9"></a>

## 9. الذراع

### 9.1 درع الساعد <code dir="ltr">Vambrace.L</code>

![درع الساعد](m2/steps/vambrace.jpg)

1. أسطوانة 10، بدون أغطية.
2. 4 قصّات. **اثنتين منها قريبة من بعض** فوق المعصم، بينهم 1.4 سم.
3. شكّل الحلقات من الملحق: عريض فوق، ويضيق لين المعصم، وبعدها يفتح مرة ثانية.
4. القصّتين القريبة تصير Sharp. هذي هي **الدرجة** اللي تفصل الساعد عن الـ Cuff.
5. Bevel Weight على الحافة السفلى بس.
6. النتيجة. Solidify <code dir="ltr">0.010</code> **كامل**.
7. فوق الذراع.

- الحافة العليا من قدام نزّلها 6 سم. هذا مكان ثنية الكوع.
- *ليش الدرجة؟* بدونها يطلع أنبوب ناعم. الدرجة والفتحة هي شكل v5.

### 9.2 درع الكوع <code dir="ltr">ElbowPlate.L</code>

![درع الكوع](m2/steps/elbow.jpg)

1. قطعة أسطوانة: 5 في 2، من برّا ولورا.
2. ارفع نقطة وحدة من فوق (العمود 3)، ونزّل اللي تحتها. يطلع شكل معيّن.
3. Lip **من فوق**: <code dir="ltr">2</code> سم و <code dir="ltr">3</code> ملم. والصف الأوسط والعمود 3 Sharp، فيطلع هرم خفيف.
4. Bevel Weight على كل الأطراف.
5. النتيجة. Solidify <code dir="ltr">0.010</code> مع Only Rim.
6. فوق الذراع والساعد.

**لا تخليه طاير:** المسافة بينه وبين الساعد حوالي نص سنتيمتر. أول محاولة عندي كان بعيد، وصار كأنه ملزوق.

<a id="s10"></a>

## 10. الرجل

### 10.1 درع الساق <code dir="ltr">Greave.L</code>

![درع الساق](m2/steps/greave.jpg)

1. أسطوانة 11. لفها من <code dir="ltr">F9</code> عشان **نقطة** تجي في نص القدام: Rotation Z = <code dir="ltr">180</code>، ثم <code dir="ltr">Ctrl+A &gt; Rotation</code>.
   - *ليش 11؟* رقم فردي يعطيك حافة من قدام، ووجه مسطح من ورا.
2. 4 قصّات. اثنتين قريبة فوق الكاحل.
3. شكّلها: ربلة الساق عريضة، والكاحل ضيق، والقدم يفتح.
4. Sharp: خط القدام، والعمود الثاني بعده من كل جهة، والقصّتين القريبة. يطلع عندك سطحين مسطحين جنب خط القدام.
5. Bevel Weight على السفلى.
6. النتيجة.

- خط القدام بارز <code dir="ltr">1</code> سم.
- الحافة السفلى من الجوانب أنزل من القدام بـ 6 سم، وتغطي الجزمة. القدام أعلى عشان القدم تتحرك.
- الحافة العليا من ورا نزّلها 8 سم. هذا مكان ثنية الركبة.

### 10.2 درع الركبة <code dir="ltr">KneePlate.L</code>

![درع الركبة](m2/steps/knee.jpg)

1. Grid: 6 في 2.
2. شكّله معيّن له جناحين.
3. اسحب النقطة الوسطى لقدام، لين <code dir="ltr">Y = -0.194</code>. هذا الرأس.
4. Sharp: الصف الأوسط، والعمود الأوسط، والـ Lip. الـ Lip من **فوق**: <code dir="ltr">1.6</code> سم و <code dir="ltr">4</code> ملم.
5. Bevel Weight فوق وتحت.
6. النتيجة. Solidify <code dir="ltr">0.010</code> **كامل**.
7. فوق الرجل.

### 10.3 الجزمة <code dir="ltr">Boot.L</code> و <code dir="ltr">Sole.L</code> و <code dir="ltr">InstepLow.L</code> و <code dir="ltr">InstepTop.L</code>

![الجزمة](m2/steps/boot.jpg)

1. مكعب طويل على Y.
2. 6 قصّات على الطول.
3. قصّة أفقية حول الجوانب، و 3 قصّات بالطول على السطح. بعدها دوّر المقطع: كل مقطع نص بيضة. **امسح الوجه السفلي**، النعل يغطيه.
4. **النعل** <code dir="ltr">Sole.L</code>: مكعب ثاني مسطح ارتفاعه <code dir="ltr">3.4</code> سم، وأعرض من الجزمة شوي. قدام الكعب ارفع أسفله <code dir="ltr">1.4</code> سم.
5. **<code dir="ltr">InstepLow.L</code>**: حدد أوجه السطح من الجزمة (6 في 2)، ثم <code dir="ltr">Shift+D</code>، ثم <code dir="ltr">P &gt; Selection</code>. بعدها <code dir="ltr">Alt+S 0.011</code>.
6. **<code dir="ltr">InstepTop.L</code>**: نفس الشيء من فوقها، بس <code dir="ltr">Alt+S 0.021</code>، عشان تركب فوق الأولى.

- الصفيحتين لها Lip من قدام: <code dir="ltr">1.6</code> سم و <code dir="ltr">4</code> ملم. وبعدها الوصفة.
- الجزمة والنعل: Mark Sharp على حواف النعل، وعلى الخط الأوسط فوق القدم. وبعدها **Weighted Normal** بس، بدون Solidify ولا Bevel.

<a id="s11"></a>

## 11. الجهة اليمين

لما تخلص **كل** اليسار وتجربه:

1. حدد القطعة، وأضف **Mirror**، و Mirror Object = <code dir="ltr">root</code>، و **أطفئ Merge**.
2. اسحب الـ Mirror **فوق** الـ Solidify.
3. **Apply للـ Mirror بس.** الباقي يبقى حي.
4. Edit Mode، ومن <code dir="ltr">Numpad 1</code> و <code dir="ltr">Alt+Z</code> حدد جهة <code dir="ltr">-X</code>، ثم <code dir="ltr">P &gt; Selection</code>.
5. سمّ الجديدة <code dir="ltr">.R</code>. الـ Sharp والـ Bevel Weight والـ Modifiers تنتقل معها.

**تأكد:** Face Orientation أزرق للجهتين.

<a id="s12"></a>

## 12. مفاصل الصفائح

كل صفيحة متحركة لها Empty خاص فيها. الـ Empty يتبع **نسبة** من المفصل اللي تحته.

![المفاصل من قدام](m2/steps/pivots_front.jpg)

![المفاصل من الجنب](m2/steps/pivots_side.jpg)

### 12.1 الجدول

| Empty | الأب | الموقع <code dir="ltr">X, Y, Z</code> | يتبع | النسبة | الصفيحة |
|---|---|---|---|---|---|
| <code dir="ltr">belt</code> | <code dir="ltr">hips</code> | <code dir="ltr">0, 0.010, 1.160</code> | <code dir="ltr">spine</code> | <code dir="ltr">0.35</code> | Belt |
| <code dir="ltr">lame_low</code> | <code dir="ltr">hips</code> | <code dir="ltr">0, 0.010, 1.160</code> | <code dir="ltr">spine</code> | <code dir="ltr">0.72</code> | WaistLower |
| <code dir="ltr">lame_up</code> | <code dir="ltr">spine</code> | <code dir="ltr">0, 0.010, 1.330</code> | <code dir="ltr">chest</code> | <code dir="ltr">0.42</code> | WaistUpper |
| <code dir="ltr">couter.L</code> | <code dir="ltr">shoulder.L</code> | <code dir="ltr">0.300, 0.035, 1.300</code> | <code dir="ltr">elbow.L</code> | <code dir="ltr">0.50</code> | ElbowPlate |
| <code dir="ltr">poleyn.L</code> | <code dir="ltr">hip.L</code> | <code dir="ltr">0.135, 0.005, 0.605</code> | <code dir="ltr">knee.L</code> | <code dir="ltr">0.72</code> | KneePlate |
| <code dir="ltr">instep.L</code> | <code dir="ltr">knee.L</code> | <code dir="ltr">0.135, 0.005, 0.113</code> | <code dir="ltr">ankle.L</code> | <code dir="ltr">0.85</code> | InstepTop |
| <code dir="ltr">pad.L</code> | <code dir="ltr">clavicle.L</code> | <code dir="ltr">0.300, 0.035, 1.580</code> | رفعة الذراع | <code dir="ltr">0.70</code> | PauldronTop |
| <code dir="ltr">pad_low.L</code> | <code dir="ltr">clavicle.L</code> | <code dir="ltr">0.300, 0.035, 1.580</code> | رفعة الذراع | <code dir="ltr">0.92</code> | PauldronLow |
| <code dir="ltr">tasset_top.L</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.150, -0.150, 1.240</code> | رفعة الفخذ | <code dir="ltr">0.12</code> إلى <code dir="ltr">0.25</code> | TassetTop |
| <code dir="ltr">tasset_mid.L</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.160, -0.130, 1.160</code> | رفعة الفخذ | <code dir="ltr">0.30</code> إلى <code dir="ltr">0.50</code> | TassetMid |
| <code dir="ltr">tasset_low.L</code> | <code dir="ltr">hips</code> | <code dir="ltr">0.160, -0.100, 1.100</code> | رفعة الفخذ | <code dir="ltr">0.52</code> إلى <code dir="ltr">0.66</code> | TassetLow |
| <code dir="ltr">apron</code> | <code dir="ltr">hips</code> | <code dir="ltr">0, -0.190, 1.135</code> | الفخذ الأعلى | <code dir="ltr">0.22</code> | FrontTop |
| <code dir="ltr">apron_low</code> | <code dir="ltr">hips</code> | <code dir="ltr">0, -0.178, 1.085</code> | الفخذ الأعلى | <code dir="ltr">0.45</code> | FrontLow |

**بدون مفصل خاص:**
- على <code dir="ltr">chest</code>: BreastPlate و FlankPlate و BackPlate والشعارين
- على <code dir="ltr">elbow.L</code>: Vambrace
- على <code dir="ltr">knee.L</code>: Greave
- على <code dir="ltr">ankle.L</code>: Boot و Sole و InstepLow

الـ Empty القديم <code dir="ltr">tasset.L</code> ما نحتاجه بعد الحين.

### 12.2 الطريقة

1. **رجّع كل المفاصل للصفر أول:** حدد كل الـ Empties، ثم <code dir="ltr">Alt+R</code>. الربط وهي مدوّرة أشهر سبب للمشاكل.
2. <code dir="ltr">Shift+A &gt; Empty &gt; Arrows</code>، واكتب الموقع والاسم.
3. اربط الـ Empty بأبوه: الابن أول، ثم الأب، ثم <code dir="ltr">Ctrl+P &gt; Object (Keep Transform)</code>.
4. اربط الصفيحة بالـ Empty بنفس الطريقة.
5. **خلّه يتبع لحاله:** حدد الـ Empty، ثم **Object Constraints > Add Object Constraint > Transform > Copy Rotation**:

| الخانة | القيمة |
|---|---|
| Target | المفصل من عمود "يتبع" |
| Target Space | **Local Space** |
| Owner Space | **Local Space** |
| Influence | النسبة من الجدول |

الطريقة هذي للست الأولى: من <code dir="ltr">belt</code> إلى <code dir="ltr">instep</code>. قارنتها مع نسختي في كل الوضعيات، والفرق صفر.

**الكتف والتنورة وصفائح الوسط:** اكتب زواياها بيدك من [الملحق](guide_ar_m2_numbers.md). هذي تتبع **الرفعة** بس، بدون لفّة الذراع، ونسبة التنورة تكبر كل ما ارتفع الفخذ. في المرحلة 7 تصير Driver.

### 12.3 وين تحط المفصل؟

![مكان المفصل](m2/steps/hinge_tasset.jpg)

نفس الصفيحة ونفس رفعة الفخذ. المفصل هو النقطة البرتقالية:

- **1 ✗** المفصل تحت: الصفيحة تلف في مكانها، والفخذ يخترقها.
- **2 ✗** المفصل ورا: الرأس الأمامي يرتفع ويقص الحزام.
- **3 ✓** المفصل عند الحافة **العليا من قدام**: الصفيحة ترتفع مع الفخذ، وحافتها تبقى تحت الحزام.

**القاعدة:** المفصل عند **الحافة المخفية**، من الجهة اللي ينفتح منها الثني. فكّر فيه زي مفصلة باب.

### 12.4 كم النسبة؟

![نسبة الركبة](m2/steps/share_knee.jpg)

الركبة مثنية 90 درجة، ودرعها يتبع: <code dir="ltr">0</code> ثم <code dir="ltr">0.5</code> ثم <code dir="ltr">0.72</code> ثم <code dir="ltr">1</code>.

- **0:** يبقى على الفخذ، والركبة مكشوفة.
- **0.5:** لسا مرتفع.
- **0.72 ✓:** يغطي رأس الركبة.
- **1:** يلصق بالساق، ويترك فراغ من فوق.

**طريقة تلقى النسبة بنفسك:** اثنِ المفصل لأقصى وضعية عندك، وحرّك Influence لين الصفيحة تغطي الزاوية. بعدها ارجع لوقفته العادية وتأكد إنها ما زالت حلوة.

<a id="s13"></a>

## 13. اختبار الحركة

**لا تأجله للنهاية.** بعد كل قطعة جرّب ثلاث وضعيات: <code dir="ltr">ready</code> و <code dir="ltr">overhead</code> و <code dir="ltr">kneel</code>. لو نجحت فيها، غالباً تنجح في الباقي.

- زوايا الجسم من جدول المرحلة 1. وثلاث وضعيات أرقامها جديدة في [الملحق](guide_ar_m2_numbers.md): <code dir="ltr">two_hand_guard</code> و <code dir="ltr">overhead</code> و <code dir="ltr">downed</code>.
- الجسم المرن ما ينثني لحاله الحين. أظهر <code dir="ltr">UpperArm</code> و <code dir="ltr">Thigh</code> القديمة مكانه في الاختبار.
- عشان تشوف التصادم: <code dir="ltr">Alt+B</code> واقطع المنظر عند المفصل.
- عشان تقيسه: أداة **Measure** من الشريط اليسار (<code dir="ltr">T</code>).

![وضعيات الجسم](m2/13_poses_body.jpg)

**متى التداخل عادي، ومتى مشكلة؟**

| الحالة | الحكم |
|---|---|
| صفيحة تنزلق تحت صفيحة | عادي ومطلوب |
| صفيحة تضغط على القماش أو الفخذ | عادي الحين. ينحل بالـ Weights في المرحلة 7 |
| صفيحة **تطلع من خلال** صفيحة فوقها | مشكلة لو تنشاف |
| فراغ تشوف منه جوا الجسم | مشكلة. مدّ الحافة المخفية |

**اللي بقي عندي بصراحة:** في كل الوضعيات الواقفة، المعدن ما يخترق معدن أكثر من 0.6 سم. في الركوع يوصل 1.8 سم، وفي السقوط 1.4 سم. لا تتعب نفسك توصل للصفر.

**ترتيب الحل لو تصادمت:**
1. غيّر النسبة (Influence).
2. حرّك مكان المفصل.
3. غيّر شكل الحافة المخفية.
4. آخر حل: زِد صفيحة، زي ما سوينا في الخصر.

<a id="s14"></a>

## 14. اختبار الضوء

![الضوء](m2/11_lips_and_facets.jpg)

من اليسار: مع Lip، وبدون Lip، وحواف حادة على كل وجه.

1. سوِّ Material مؤقت: Base Color رمادي غامق، و Metallic = <code dir="ltr">1</code>، و Roughness = <code dir="ltr">0.4</code>.
2. Area Light واحد من الجنب ومن فوق، والخلفية غامقة.
3. لف الحارس. لازم تشوف **خط مضيء** يمشي على الـ Lip في الكتف والحزام والتنورة.

**درسين طلعت بها:**
- **الـ Lip أهم من الـ Bevel.** الـ Bevel عرضه 3.5 ملم، أصغر بكثير من بكسل واحد في اللعبة (حوالي 1.3 سم). الـ Lip عرضه 2 سم تقريباً.
- **الشكل لحاله ما يكفي في ظلام اللعبة.** بعيد عن إيكو الدرع ما يبان أوضح من المرحلة 1. هذا شغل المواد في المرحلة 6. فلا تزيد تفاصيل عشان الظلام.

<a id="s15"></a>

## 15. فحص النظافة

لكل قطعة، قبل ما تنتقل للي بعدها:

| الفحص | الطريقة | المطلوب |
|---|---|---|
| نقاط مكررة | <code dir="ltr">A</code> ثم <code dir="ltr">M &gt; By Distance</code> | <code dir="ltr">Removed 0 vertices</code> |
| اتجاه الأوجه | **Overlays > Face Orientation** | أزرق من برّا |
| حواف غلط | **Select > All by Trait > Non Manifold** | بس أطراف الصفيحة المفتوحة |
| نقاط سايبة | **Select > All by Trait > Loose Geometry** | ولا شيء |
| أوجه جوا المجسم | **Select > All by Trait > Interior Faces** | ولا شيء |
| Scale | <code dir="ltr">N &gt; Item</code> | <code dir="ltr">1, 1, 1</code> |
| خط النص | قطع الـ Mirror | <code dir="ltr">X = 0</code> بالضبط |

**فحص النسخة النهائية:** الـ Modifiers ممكن تطلع مشاكل ما تشوفها في الشبكة. انسخ القطعة، ثم **Object > Convert > Mesh**، وافحص النسخة. بعدها امسحها.

بعد الـ Bevel بتلقى وجه أو وجهين بأكثر من 4 أضلاع عند نهاية الحافة. هذا عادي، لأن الصفيحة ما تنثني.

**المثلثات** (مع الـ Modifiers، من **Statistics**):

| الجزء | عندي | الحد |
|---|---|---|
| الصدر والظهر | 1,224 | 2,000 |
| الأكتاف | 1,152 | 1,200 |
| الذراعين | 1,128 | 1,200 |
| الحزام والتنورة | 814 | 850 |
| الرجلين والجزم | 1,940 | 2,000 |
| **المجموع** | **6,258** | **7,250** |

![الشبكة](m2/17_wireframe_close.jpg)

الصف الأول هو اللي تسويه بيدك. الثاني بعد الـ Modifiers.

<a id="s16"></a>

## 16. أخطاء شائعة وكيف ترجع منها

**1. السماكة طلعت لبرّا**

![خطأ 1](m2/steps/mistake_1.jpg)

السبب: الأوجه مقلوبة. الحل: Edit Mode، <code dir="ltr">A</code>، ثم <code dir="ltr">Shift+N</code>. لو بقيت مقلوبة: <code dir="ltr">Alt+N &gt; Flip</code>. لا تعالجها بتغيير الـ Offset، لأن الـ Normals بتبقى غلط في Godot.

**2. الـ Bevel عريض زيادة**

![خطأ 2](m2/steps/mistake_2.jpg)

الصفيحة تصير صابونة. ارجع لـ <code dir="ltr">0.0035</code>. ولو الرقم صغير والشكل عريض، شوف الخطأ 3.

**3. الـ Scale ما تطبّق**

![خطأ 3](m2/steps/mistake_3.jpg)

الـ Bevel رفيع من جهة وعريض من جهة. الحل: <code dir="ltr">Ctrl+A &gt; Scale</code>، وبعدها راجع رقم الـ Bevel والـ Solidify.

**4. الـ Lip بدون خط**

![خطأ 4](m2/steps/mistake_4.jpg)

القصّة مو Sharp، أو **Keep Sharp** مطفي في Weighted Normal.

| المشكلة | السبب | الحل |
|---|---|---|
| الـ Bevel ما يظهر أبداً | Limit Method مو Weight، أو الحواف بدون وزن | حدد الحواف واكتب <code dir="ltr">1</code> في Mean Bevel Weight |
| الـ Bevel على كل الحواف | Limit Method = None | خله **Weight** |
| خط مفتوح في النص | نقاط مو على <code dir="ltr">X = 0</code> | اكتب <code dir="ltr">X = 0</code>، وفعّل Merge |
| وجه أسود في نص الصفيحة | فيه وجه داخلي على خط المراية | امسح الوجه اللي على <code dir="ltr">X = 0</code> |
| السطح فيه بقع ضوء غريبة | نقاط الصف مو منتظمة، أو وجه ملتوي | <code dir="ltr">G G</code> ورتّب النقاط. أو كليك يمين **> Smooth Vertices** مرة وحدة |
| الزوايا متشابكة | Bevel أكبر من المسافة | صغّره، وفعّل Clamp Overlap |
| القصّة ما تصير موازية | Even مطفي | <code dir="ltr">E</code> وأنت تحرك، ثم <code dir="ltr">F</code> |
| الـ Lip سميك في مكان ورفيع في مكان | Even Thickness مطفي | فعّله في Solidify |
| الصفيحة نطّت بعد الربط | انربطت والمفاصل مدوّرة | <code dir="ltr">Ctrl+Z</code>، ثم <code dir="ltr">Alt+R</code> للكل، واربط من جديد |
| Copy Rotation يلفها بمكان غلط | الـ Space على World | خل الاثنين **Local Space** |
| الشكل كله شرايح رفيعة | الحواف الظاهرة كثيرة ومتقاربة | كبّر الصفيحة، وقلل الظاهر من اللي تحتها |

**لو خربت قطعة كاملة:** لا تصلّح فوق الغلط. ارجع للشبكة المفتوحة قبل الـ Lip. عشان كذا **احفظ نسخة من كل قطعة قبل قصّة الـ Lip** (<code dir="ltr">Shift+D</code> ثم <code dir="ltr">H</code>).

**أفكار جربتها وفشلت، فلا تعيدها:**
- صفيحة خصر وحدة: تقص الحزام 4 سم.
- مفصل واحد للتنورة كلها: إما تخترق الحزام أو الفخذ.
- حواف حادة على كل وجه: تطلع زي كورة ديسكو.
- Only Rim لكل القطع: ينشاف من خلال درع الكتف والركبة.

<a id="s17"></a>

## 17. قائمة التسليم

- [ ] صفيحة التدريب سويتها مرتين بدون الدليل
- [ ] كل صفيحة: Mirror ثم Solidify ثم Bevel ثم Weighted Normal، وكلها حية
- [ ] ما فيه حلقات مفصل على أي صفيحة
- [ ] 3 حلقات عند كل مفصل في الجسم المرن
- [ ] الشعارين نحيفين وأطرافهم حادة
- [ ] الارتفاع 2.02، وعرض الأكتاف 1.04، والخوذة واليدين ما تغيّرت
- [ ] كل الوضعيات مجرّبة، ومكتوب عندك وين التصادم
- [ ] خط الضوء يبان على الـ Lip
- [ ] فحص النظافة كامل، و Scale = 1
- [ ] المثلثات أقل من 7,250
- [ ] نسخة محفوظة باسم مختلف

</div>
