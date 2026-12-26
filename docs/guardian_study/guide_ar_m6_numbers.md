<div dir="rtl">

# أرقام الخامات (المرحلة 6)

هذا ملحق [دليل المرحلة 6](guide_ar_m6.md). الشرح هناك، وهنا الأرقام بس.

- الألوان مكتوبة <code dir="ltr">Hex</code>: الصقها في خانة اللون في Blender أو Godot.
- المسافات **بالمتر**. الطاقة رقم بدون وحدة: <code dir="ltr">1.0</code> يعني لون المصدر كامل.
- أسماء القيم هي نفسها في شيدر Godot.

## 1. الخامة نفسها (في الخيارات الثلاث)

| القطعة | <code dir="ltr">body_color</code> | <code dir="ltr">rough</code> | <code dir="ltr">metal</code> | <code dir="ltr">shine</code> | <code dir="ltr">wrap</code> | <code dir="ltr">worn_color</code> | <code dir="ltr">worn</code> | <code dir="ltr">shelter</code> | <code dir="ltr">vary</code> | <code dir="ltr">vary_size</code> |
|---|---|---|---|---|---|---|---|---|---|---|
| الدرع | <code dir="ltr">#373641</code> | <code dir="ltr">0.54</code> | <code dir="ltr">0.55</code> |  |  | <code dir="ltr">#757382</code> | <code dir="ltr">0.55</code> | <code dir="ltr">0.8</code> | <code dir="ltr">0.14</code> | <code dir="ltr">0.11</code> |
| صفائح الكتف والصدر | <code dir="ltr">#41404C</code> | <code dir="ltr">0.5</code> | <code dir="ltr">0.55</code> |  |  | <code dir="ltr">#858291</code> | <code dir="ltr">0.55</code> | <code dir="ltr">0.8</code> | <code dir="ltr">0.14</code> | <code dir="ltr">0.11</code> |
| القناع | <code dir="ltr">#343340</code> | <code dir="ltr">0.36</code> | <code dir="ltr">0.65</code> |  |  | <code dir="ltr">#757385</code> | <code dir="ltr">0.45</code> | <code dir="ltr">0.65</code> | <code dir="ltr">0.05</code> | <code dir="ltr">0.14</code> |
| الذهب (حرف V) | <code dir="ltr">#A87D40</code> | <code dir="ltr">0.42</code> | <code dir="ltr">0.85</code> |  |  | <code dir="ltr">#E0B266</code> | <code dir="ltr">0.6</code> | <code dir="ltr">0.5</code> | <code dir="ltr">0.16</code> | <code dir="ltr">0.05</code> |
| القرون | <code dir="ltr">#A87D40</code> | <code dir="ltr">0.44</code> | <code dir="ltr">0.75</code> |  |  |  |  | <code dir="ltr">0.35</code> | <code dir="ltr">0.18</code> | <code dir="ltr">0.07</code> |
| واقي السيف والرمانة | <code dir="ltr">#946E38</code> | <code dir="ltr">0.46</code> | <code dir="ltr">0.85</code> |  |  | <code dir="ltr">#CCA15C</code> | <code dir="ltr">0.5</code> |  | <code dir="ltr">0.14</code> | <code dir="ltr">0.05</code> |
| الوشاح | <code dir="ltr">#22253B</code> | <code dir="ltr">0.96</code> | <code dir="ltr">0</code> | <code dir="ltr">0.15</code> | <code dir="ltr">0.45</code> |  |  | <code dir="ltr">0.85</code> | <code dir="ltr">0.12</code> | <code dir="ltr">0.06</code> |
| العباءة | <code dir="ltr">#25283A</code> | <code dir="ltr">1</code> | <code dir="ltr">0</code> | <code dir="ltr">0.1</code> | <code dir="ltr">0.3</code> | <code dir="ltr">#4C4F69</code> | <code dir="ltr">0.7</code> | <code dir="ltr">0.7</code> | <code dir="ltr">0.38</code> | <code dir="ltr">0.13</code> |
| القفاز والجسم الليّن | <code dir="ltr">#2B2A2E</code> | <code dir="ltr">0.78</code> | <code dir="ltr">0</code> | <code dir="ltr">0.3</code> | <code dir="ltr">0.2</code> |  |  | <code dir="ltr">0.8</code> | <code dir="ltr">0.15</code> | <code dir="ltr">0.04</code> |
| المقبض | <code dir="ltr">#382B21</code> | <code dir="ltr">0.88</code> | <code dir="ltr">0</code> | <code dir="ltr">0.2</code> | <code dir="ltr">0.2</code> |  |  |  | <code dir="ltr">0.2</code> | <code dir="ltr">0.03</code> |
| النصل | <code dir="ltr">#38373E</code> | <code dir="ltr">0.52</code> | <code dir="ltr">0.7</code> |  |  |  |  |  | <code dir="ltr">0.22</code> | <code dir="ltr">0.1</code> |
| حد السيف | <code dir="ltr">#9E753D</code> | <code dir="ltr">0.4</code> | <code dir="ltr">0.8</code> |  |  |  |  |  |  |  |

الخانة الفاضية = القيمة العادية: <code dir="ltr">shine 0.5</code>، <code dir="ltr">wrap 0</code>، <code dir="ltr">shelter 0.7</code>، والباقي صفر.

**قيم زيادة لبعض القطع:**

| القطعة | القيم |
|---|---|
| الدرع | <code dir="ltr">worn_narrow</code> = <code dir="ltr">2.5</code>، <code dir="ltr">plate_vary</code> = <code dir="ltr">0.22</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.35</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">5</code> |
| صفائح الكتف والصدر | <code dir="ltr">worn_narrow</code> = <code dir="ltr">2.5</code>، <code dir="ltr">plate_vary</code> = <code dir="ltr">0.22</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.35</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">5</code> |
| القناع | <code dir="ltr">worn_narrow</code> = <code dir="ltr">2</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2.6</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.8</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">3</code> |
| الذهب (حرف V) | <code dir="ltr">worn_narrow</code> = <code dir="ltr">1.5</code>، <code dir="ltr">contour</code> = <code dir="ltr">0.5</code>، <code dir="ltr">own_power</code> = <code dir="ltr">1.6</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.5</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">4</code> |
| القرون | <code dir="ltr">contour</code> = <code dir="ltr">0.45</code>، <code dir="ltr">own_flat</code> = <code dir="ltr">0.65</code>، <code dir="ltr">own_power</code> = <code dir="ltr">1.4</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0</code> |
| واقي السيف والرمانة | <code dir="ltr">worn_narrow</code> = <code dir="ltr">2</code>، <code dir="ltr">contour</code> = <code dir="ltr">0.5</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.3</code> |
| الوشاح | <code dir="ltr">sheen_color</code> = <code dir="ltr">#737AB2</code>، <code dir="ltr">sheen</code> = <code dir="ltr">0.05</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2.4</code>، <code dir="ltr">inside_share</code> = <code dir="ltr">0.5</code> |
| العباءة | <code dir="ltr">worn_narrow</code> = <code dir="ltr">1.6</code>، <code dir="ltr">vary_stretch</code> = <code dir="ltr">1, 0.28, 1</code>، <code dir="ltr">own_power</code> = <code dir="ltr">1.5</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0.5</code>، <code dir="ltr">inside_share</code> = <code dir="ltr">0.55</code> |
| القفاز والجسم الليّن | <code dir="ltr">own_power</code> = <code dir="ltr">2</code> |
| المقبض | <code dir="ltr">grip_seam</code> = <code dir="ltr">0.55</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2</code> |
| النصل | <code dir="ltr">vary_stretch</code> = <code dir="ltr">1, 0.35, 1</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2.4</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.15</code> |

## 2. الخيار A، فولاذ منتصف الليل

| القطعة | القيم |
|---|---|
| **الكل**، إلا اللي تحت | <code dir="ltr">own_color</code> = <code dir="ltr">#D6D1ED</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.145</code>، <code dir="ltr">rim_color</code> = <code dir="ltr">#DBD6F2</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.23</code>، <code dir="ltr">rim_power</code> = <code dir="ltr">2.2</code>، <code dir="ltr">rim_top</code> = <code dir="ltr">0.5</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0.5</code>، <code dir="ltr">glow_color</code> = <code dir="ltr">#FFC76B</code> |
| القناع | <code dir="ltr">own_energy</code> = <code dir="ltr">0.165</code> |
| الذهب (حرف V) | <code dir="ltr">own_color</code> = <code dir="ltr">#FFC975</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.16</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code> |
| القرون | <code dir="ltr">own_color</code> = <code dir="ltr">#FFC975</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.16</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code> |
| واقي السيف والرمانة | <code dir="ltr">own_color</code> = <code dir="ltr">#FFC975</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.09</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code> |
| الوشاح | <code dir="ltr">own_color</code> = <code dir="ltr">#949CE6</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.15</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.06</code> |
| العباءة | <code dir="ltr">own_color</code> = <code dir="ltr">#99A1E6</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.24</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.1</code> |
| القفاز والجسم الليّن | <code dir="ltr">own_energy</code> = <code dir="ltr">0.14</code> |
| المقبض | <code dir="ltr">own_energy</code> = <code dir="ltr">0.04</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code> |
| النصل | <code dir="ltr">own_energy</code> = <code dir="ltr">0.024</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.36</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code>، <code dir="ltr">crack_energy</code> = <code dir="ltr">0.07</code> |
| حد السيف | <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.36</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code> |
| العيون | <code dir="ltr">eye_color</code> = <code dir="ltr">#FFC766</code>، <code dir="ltr">eye_energy</code> = <code dir="ltr">1.45</code>، <code dir="ltr">halo_energy</code> = <code dir="ltr">0.16</code> |

## 3. الخيار B، ذهب ملكي

| القطعة | القيم |
|---|---|
| **الكل**، إلا اللي تحت | <code dir="ltr">own_color</code> = <code dir="ltr">#F0DBCC</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.165</code>، <code dir="ltr">rim_color</code> = <code dir="ltr">#FFE0B2</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.21</code>، <code dir="ltr">rim_power</code> = <code dir="ltr">1.8</code>، <code dir="ltr">rim_top</code> = <code dir="ltr">0.6</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0.2</code>، <code dir="ltr">glow_color</code> = <code dir="ltr">#FFC76B</code>، <code dir="ltr">trim</code> = <code dir="ltr">0.85</code>، <code dir="ltr">trim_color</code> = <code dir="ltr">#BD8C47</code>، <code dir="ltr">trim_energy</code> = <code dir="ltr">0.34</code> |
| القناع | <code dir="ltr">own_energy</code> = <code dir="ltr">0.19</code>، <code dir="ltr">trim</code> = <code dir="ltr">0.35</code> |
| الذهب (حرف V) | <code dir="ltr">body_color</code> = <code dir="ltr">#C7964C</code>، <code dir="ltr">rough</code> = <code dir="ltr">0.36</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#FFC973</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.3</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.8</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| القرون | <code dir="ltr">body_color</code> = <code dir="ltr">#C7964C</code>، <code dir="ltr">rough</code> = <code dir="ltr">0.38</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#FFC973</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.27</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| واقي السيف والرمانة | <code dir="ltr">body_color</code> = <code dir="ltr">#A88042</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#FFC973</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.12</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| الوشاح | <code dir="ltr">own_color</code> = <code dir="ltr">#9EA1E0</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.15</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.08</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| العباءة | <code dir="ltr">own_color</code> = <code dir="ltr">#A3A6E0</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.24</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.12</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| القفاز والجسم الليّن | <code dir="ltr">own_energy</code> = <code dir="ltr">0.14</code> |
| المقبض | <code dir="ltr">own_energy</code> = <code dir="ltr">0.04</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code> |
| النصل | <code dir="ltr">own_energy</code> = <code dir="ltr">0.024</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.46</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code>، <code dir="ltr">crack_energy</code> = <code dir="ltr">0.1</code> |
| حد السيف | <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.46</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code> |
| العيون | <code dir="ltr">eye_color</code> = <code dir="ltr">#FFC766</code>، <code dir="ltr">eye_energy</code> = <code dir="ltr">1.55</code>، <code dir="ltr">halo_energy</code> = <code dir="ltr">0.19</code> |

## 4. الخيار C، إشعاع قديم

| القطعة | القيم |
|---|---|
| **الكل**، إلا اللي تحت | <code dir="ltr">own_color</code> = <code dir="ltr">#BDB8E0</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.075</code>، <code dir="ltr">rim_color</code> = <code dir="ltr">#FFF0D1</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.5</code>، <code dir="ltr">rim_power</code> = <code dir="ltr">1.7</code>، <code dir="ltr">rim_top</code> = <code dir="ltr">0.35</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0.1</code>، <code dir="ltr">glow_color</code> = <code dir="ltr">#FFD98A</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0.56</code>، <code dir="ltr">seam_soft</code> = <code dir="ltr">0.26</code>، <code dir="ltr">trim_width</code> = <code dir="ltr">0.007</code> |
| القناع | <code dir="ltr">own_energy</code> = <code dir="ltr">0.15</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0.2</code> |
| صفائح الكتف والصدر | <code dir="ltr">seam_body</code> = <code dir="ltr">0.3</code> |
| الذهب (حرف V) | <code dir="ltr">own_color</code> = <code dir="ltr">#FFCF7A</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.22</code>، <code dir="ltr">glow_energy</code> = <code dir="ltr">0.2</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| القرون | <code dir="ltr">own_color</code> = <code dir="ltr">#FFCF7A</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.16</code>، <code dir="ltr">glow_energy</code> = <code dir="ltr">0.17</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| واقي السيف والرمانة | <code dir="ltr">own_color</code> = <code dir="ltr">#FFCF7A</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.1</code>، <code dir="ltr">glow_energy</code> = <code dir="ltr">0.03</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| الوشاح | <code dir="ltr">own_color</code> = <code dir="ltr">#999EE3</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.12</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.11</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| العباءة | <code dir="ltr">own_color</code> = <code dir="ltr">#9EA1E3</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.18</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.26</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">1</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| القفاز والجسم الليّن | <code dir="ltr">own_energy</code> = <code dir="ltr">0.11</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| المقبض | <code dir="ltr">own_energy</code> = <code dir="ltr">0.04</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| النصل | <code dir="ltr">own_energy</code> = <code dir="ltr">0.02</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.54</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code>، <code dir="ltr">crack_energy</code> = <code dir="ltr">0.2</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| حد السيف | <code dir="ltr">rim_energy</code> = <code dir="ltr">0</code>، <code dir="ltr">edge_energy</code> = <code dir="ltr">0.54</code>، <code dir="ltr">edge_low</code> = <code dir="ltr">0.16</code>، <code dir="ltr">seam_energy</code> = <code dir="ltr">0</code> |
| العيون | <code dir="ltr">eye_color</code> = <code dir="ltr">#FFCC70</code>، <code dir="ltr">eye_energy</code> = <code dir="ltr">1.7</code>، <code dir="ltr">halo_energy</code> = <code dir="ltr">0.24</code> |

## 5. حصة كل قطعة من ضوءه (قناة B في الماسك)

<code dir="ltr">1.0</code> = الضوء كامل. القيمة تتدرج من فوق القطعة لتحتها.

| القطعة | فوق | تحت |
|---|---|---|
| الخوذة والقناع | <code dir="ltr">1</code> | <code dir="ltr">0.85</code> |
| العيون | <code dir="ltr">1</code> | <code dir="ltr">1</code> |
| القرون | <code dir="ltr">1</code> | <code dir="ltr">1</code> |
| الكتف، الصفيحة العليا | <code dir="ltr">1</code> | <code dir="ltr">0.8</code> |
| الكتف، الصفيحة السفلى | <code dir="ltr">0.7</code> | <code dir="ltr">0.55</code> |
| الوشاح | <code dir="ltr">0.72</code> | <code dir="ltr">0.6</code> |
| صفيحة الصدر | <code dir="ltr">0.95</code> | <code dir="ltr">0.72</code> |
| صفيحة الظهر | <code dir="ltr">0.95</code> | <code dir="ltr">0.72</code> |
| الجنب | <code dir="ltr">0.62</code> | <code dir="ltr">0.52</code> |
| حرف V قدام | <code dir="ltr">1</code> | <code dir="ltr">1</code> |
| حرف V ورا | <code dir="ltr">1</code> | <code dir="ltr">1</code> |
| صفائح الخصر | <code dir="ltr">0.52</code> | <code dir="ltr">0.46</code> |
| الحزام | <code dir="ltr">0.52</code> | <code dir="ltr">0.48</code> |
| الصفيحة الأمامية | <code dir="ltr">0.48</code> | <code dir="ltr">0.42</code> |
| صفائح الفخذ | <code dir="ltr">0.5</code> | <code dir="ltr">0.44</code> |
| الكوع | <code dir="ltr">0.55</code> | <code dir="ltr">0.5</code> |
| الساعد | <code dir="ltr">0.55</code> | <code dir="ltr">0.48</code> |
| اليد | <code dir="ltr">0.42</code> | <code dir="ltr">0.4</code> |
| الركبة | <code dir="ltr">0.55</code> | <code dir="ltr">0.46</code> |
| الساق | <code dir="ltr">0.48</code> | <code dir="ltr">0.42</code> |
| ظهر القدم | <code dir="ltr">0.46</code> | <code dir="ltr">0.42</code> |
| الحذاء | <code dir="ltr">0.44</code> | <code dir="ltr">0.42</code> |
| النعل | <code dir="ltr">0.3</code> | <code dir="ltr">0.28</code> |
| العباءة | <code dir="ltr">0.5</code> | <code dir="ltr">0.5</code> |
| الرقبة | <code dir="ltr">0.3</code> | <code dir="ltr">0.3</code> |
| الجسم الليّن | <code dir="ltr">0.34</code> | <code dir="ltr">0.3</code> |
| السيف | <code dir="ltr">0.5</code> | <code dir="ltr">0.5</code> |

الحدود الذهبية والخطوط المضيئة تطلع كاملة بس على القطع اللي حصتها فوق <code dir="ltr">0.80</code>: الراس والأكتاف والصدر والظهر.

## 6. رقم كل عالم

| المكان | <code dir="ltr">own_world</code> |
|---|---|
| المحيط (A و B و C) | <code dir="ltr">1</code> |
| خلفية تجربة غامقة | <code dir="ltr">0.35</code> |
| إضاءة الاستديو | <code dir="ltr">0.25</code> |
| خلفية تجربة فاتحة | <code dir="ltr">0.1</code> |

- **ضوءه والـ Rim** ينضربون في الرقم كامل.
- **الذهب المضيء والحد والشقوق** ينضربون في **الجذر التربيعي** حقه، عشان ما ينطفون بسرعة: <code dir="ltr">0.35</code> يصير <code dir="ltr">0.59</code>.
- **العيون** ما تتأثر.

## 7. شقوق النصل

بالسنتيمتر على النصل. أول رقم **من النص لجنب**، والثاني **من بداية النصل عند الواقي لفوق**.

| الوجه | الخط |
|---|---|
| الأول | <code dir="ltr">-6.2, 18.9</code> ← <code dir="ltr">-3.0, 24.1</code> ← <code dir="ltr">-0.8, 25.4</code> ← <code dir="ltr">2.2, 30.9</code> ← <code dir="ltr">6.0, 34.1</code> |
| الأول | <code dir="ltr">-0.8, 25.4</code> ← <code dir="ltr">-1.4, 29.8</code> ← <code dir="ltr">-0.4, 33.5</code> |
| الأول | <code dir="ltr">-7.4, 44.9</code> ← <code dir="ltr">-4.0, 47.9</code> ← <code dir="ltr">-1.2, 53.0</code> ← <code dir="ltr">3.0, 55.6</code> ← <code dir="ltr">7.1, 61.6</code> |
| الأول | <code dir="ltr">3.0, 55.6</code> ← <code dir="ltr">3.4, 59.4</code> |
| الأول | <code dir="ltr">-4.0, 47.9</code> ← <code dir="ltr">-5.2, 51.8</code> |
| الأول | <code dir="ltr">-6.0, 68.8</code> ← <code dir="ltr">-2.2, 72.6</code> ← <code dir="ltr">0.6, 73.4</code> ← <code dir="ltr">4.0, 78.8</code> |
| الأول | <code dir="ltr">-2.2, 72.6</code> ← <code dir="ltr">-1.8, 76.8</code> |
| الثاني | <code dir="ltr">6.6, 13.9</code> ← <code dir="ltr">2.8, 18.9</code> ← <code dir="ltr">0.4, 20.7</code> ← <code dir="ltr">-3.0, 26.1</code> |
| الثاني | <code dir="ltr">0.4, 20.7</code> ← <code dir="ltr">1.2, 24.1</code> |
| الثاني | <code dir="ltr">7.4, 38.9</code> ← <code dir="ltr">3.6, 41.9</code> ← <code dir="ltr">1.4, 47.4</code> ← <code dir="ltr">-2.6, 49.9</code> ← <code dir="ltr">-7.0, 55.2</code> |
| الثاني | <code dir="ltr">-2.6, 49.9</code> ← <code dir="ltr">-2.2, 54.2</code> |
| الثاني | <code dir="ltr">6.8, 64.5</code> ← <code dir="ltr">3.0, 67.5</code> ← <code dir="ltr">0.8, 72.4</code> ← <code dir="ltr">-3.6, 75.6</code> |
| الثاني | <code dir="ltr">3.0, 67.5</code> ← <code dir="ltr">4.4, 71.2</code> |

## 8. تلميع B (تحديث التلميع)

مكتوب هنا **اللي تغيّر عن B بس**. الباقي من القسمين 1 و3.

**أ. B أغمق:**

| القطعة | القيم |
|---|---|
| **الكل** (الدرع، الأكتاف، القناع، القفاز، القماش) | <code dir="ltr">own_color</code> = <code dir="ltr">#E0DEF7</code>، <code dir="ltr">rim_color</code> = <code dir="ltr">#FFE6C2</code>، <code dir="ltr">rim_side</code> = <code dir="ltr">1</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.46</code>، <code dir="ltr">rim_power</code> = <code dir="ltr">2</code>، <code dir="ltr">rim_top</code> = <code dir="ltr">0.3</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0</code>، <code dir="ltr">atlas_share</code> = <code dir="ltr">1</code>، <code dir="ltr">depth_shade</code> = <code dir="ltr">0.85</code>، <code dir="ltr">depth_floor</code> = <code dir="ltr">0.18</code>، <code dir="ltr">trim_energy</code> = <code dir="ltr">0.62</code>، <code dir="ltr">trim_pixels</code> = <code dir="ltr">1.35</code> |
| الدرع | <code dir="ltr">body_color</code> = <code dir="ltr">#262732</code>، <code dir="ltr">metal</code> = <code dir="ltr">0.8</code>، <code dir="ltr">rough</code> = <code dir="ltr">0.52</code>، <code dir="ltr">spec_gain</code> = <code dir="ltr">1.15</code>، <code dir="ltr">worn_color</code> = <code dir="ltr">#66697A</code>، <code dir="ltr">worn</code> = <code dir="ltr">0.6</code>، <code dir="ltr">shelter</code> = <code dir="ltr">0.92</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.05</code>، <code dir="ltr">own_power</code> = <code dir="ltr">4</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">1.1</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">9</code>، <code dir="ltr">bevel_energy</code> = <code dir="ltr">0.5</code> |
| صفائح الكتف والصدر | <code dir="ltr">body_color</code> = <code dir="ltr">#262733</code>، <code dir="ltr">metal</code> = <code dir="ltr">0.8</code>، <code dir="ltr">rough</code> = <code dir="ltr">0.5</code>، <code dir="ltr">spec_gain</code> = <code dir="ltr">1.1</code>، <code dir="ltr">worn_color</code> = <code dir="ltr">#707385</code>، <code dir="ltr">worn</code> = <code dir="ltr">0.6</code>، <code dir="ltr">shelter</code> = <code dir="ltr">0.92</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.075</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2.4</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">0.85</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">9</code>، <code dir="ltr">bevel_energy</code> = <code dir="ltr">0.65</code>، <code dir="ltr">chest_color</code> = <code dir="ltr">#FFF2EB</code>، <code dir="ltr">chest_energy</code> = <code dir="ltr">0.34</code>، <code dir="ltr">low_power</code> = <code dir="ltr">2.2</code> |
| القناع | <code dir="ltr">body_color</code> = <code dir="ltr">#252837</code>، <code dir="ltr">metal</code> = <code dir="ltr">0.8</code>، <code dir="ltr">rough</code> = <code dir="ltr">0.4</code>، <code dir="ltr">spec_gain</code> = <code dir="ltr">1.3</code>، <code dir="ltr">worn_color</code> = <code dir="ltr">#5C6178</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#C2D1FF</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.205</code>، <code dir="ltr">own_power</code> = <code dir="ltr">3.4</code>، <code dir="ltr">own_gloss</code> = <code dir="ltr">1.2</code>، <code dir="ltr">own_gloss_power</code> = <code dir="ltr">4</code>، <code dir="ltr">bevel_energy</code> = <code dir="ltr">0.45</code>، <code dir="ltr">trim</code> = <code dir="ltr">0</code>، <code dir="ltr">rim_color</code> = <code dir="ltr">#E0E6FF</code>، <code dir="ltr">halo_near</code> = <code dir="ltr">0.1</code>، <code dir="ltr">heart_near</code> = <code dir="ltr">0</code>، <code dir="ltr">far_calm</code> = <code dir="ltr">1</code>، <code dir="ltr">heart_energy</code> = <code dir="ltr">1.7</code> |
| القفاز والجسم الليّن | <code dir="ltr">body_color</code> = <code dir="ltr">#1B1C22</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.05</code>، <code dir="ltr">depth_shade</code> = <code dir="ltr">0.9</code>، <code dir="ltr">bevel_energy</code> = <code dir="ltr">0.15</code> |
| الوشاح | <code dir="ltr">body_color</code> = <code dir="ltr">#1B1D34</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#99A6FF</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.12</code>، <code dir="ltr">own_power</code> = <code dir="ltr">3.2</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.16</code> |
| العباءة | <code dir="ltr">body_color</code> = <code dir="ltr">#1C1F30</code>، <code dir="ltr">worn_color</code> = <code dir="ltr">#3D4059</code>، <code dir="ltr">own_color</code> = <code dir="ltr">#99A6FF</code>، <code dir="ltr">own_energy</code> = <code dir="ltr">0.1</code>، <code dir="ltr">own_power</code> = <code dir="ltr">2.4</code>، <code dir="ltr">own_worn</code> = <code dir="ltr">0.2</code>، <code dir="ltr">rim_energy</code> = <code dir="ltr">0.16</code> |
| المقبض | <code dir="ltr">own_energy</code> = <code dir="ltr">0.03</code> |
| النصل | <code dir="ltr">body_color</code> = <code dir="ltr">#2B2C37</code>، <code dir="ltr">metal</code> = <code dir="ltr">0.8</code>، <code dir="ltr">spec_gain</code> = <code dir="ltr">1.1</code>، <code dir="ltr">crack_near</code> = <code dir="ltr">9</code>، <code dir="ltr">tip_spill</code> = <code dir="ltr">1.5</code> |
| حد السيف | <code dir="ltr">tip_near</code> = <code dir="ltr">2.2</code> |
| العيون | <code dir="ltr">eye_near</code> = <code dir="ltr">0.68</code>، <code dir="ltr">eye_deep</code> = <code dir="ltr">1</code> |

**ب. الحافة الخفيفة تحت** (تنضاف فوق أ، على الدرع والقفاز والعباءة):

| القطعة | القيم |
|---|---|
| **الكل** | <code dir="ltr">low_color</code> = <code dir="ltr">#E6E6FF</code>، <code dir="ltr">low_energy</code> = <code dir="ltr">0.5</code>، <code dir="ltr">low_power</code> = <code dir="ltr">2.4</code>، <code dir="ltr">low_worn</code> = <code dir="ltr">0.25</code> |
| العباءة | <code dir="ltr">low_color</code> = <code dir="ltr">#BDC7FF</code>، <code dir="ltr">low_energy</code> = <code dir="ltr">0.46</code>، <code dir="ltr">low_worn</code> = <code dir="ltr">0.3</code>، <code dir="ltr">crest_energy</code> = <code dir="ltr">0.085</code>، <code dir="ltr">low_power</code> = <code dir="ltr">2.2</code> |

**وش تعني الأسماء الجديدة:**

| الاسم | يعني |
|---|---|
| <code dir="ltr">rim_side</code> | <code dir="ltr">1</code> = الـ Rim من جهة وحدة |
| <code dir="ltr">depth_shade</code> و<code dir="ltr">depth_floor</code> | قوة الظل في الأماكن المدسوسة، وأقل نور يبقى فيها |
| <code dir="ltr">bevel_energy</code> | لمعة على الحواف البارزة |
| <code dir="ltr">chest_color</code> و<code dir="ltr">chest_energy</code> | نفس الشيء، لحواف الصدر |
| <code dir="ltr">low_color</code> و<code dir="ltr">low_energy</code> و<code dir="ltr">low_power</code> و<code dir="ltr">low_worn</code> | الحافة الخفيفة تحت: لونها، قوتها، نحفها، وحصة الحواف البالية |
| <code dir="ltr">crest_energy</code> | ظهر الطية المايلة في العباءة |
| <code dir="ltr">halo_near</code> و<code dir="ltr">eye_near</code> و<code dir="ltr">eye_deep</code> | الهالة والعين من قريب |
| <code dir="ltr">heart_energy</code> و<code dir="ltr">heart_near</code> | ضوء القناع حول العين، من بعيد ومن قريب |
| <code dir="ltr">crack_near</code> و<code dir="ltr">tip_near</code> و<code dir="ltr">tip_spill</code> | الشقوق وراس السيف من قريب |
| <code dir="ltr">far_calm</code> | يهدّي حواف القناع من بعيد |
| <code dir="ltr">trim_pixels</code> | أقل عرض للخط الذهبي على الشاشة، بالبكسل |
| <code dir="ltr">atlas_share</code> | خذ المسافة من الصورة، مو من النقاط |

</div>
