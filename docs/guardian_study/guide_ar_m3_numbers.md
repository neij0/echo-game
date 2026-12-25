<div dir="rtl">

# أرقام الخوذة والقرون (المرحلة 3)

هذا ملحق [دليل المرحلة 3](guide_ar_m3.md). الشرح هناك، وهنا الأرقام بس.

- كل الأرقام بالمتر، **Global**، من <code dir="ltr">N &gt; Item</code> في Edit Mode. الترتيب <code dir="ltr">X, Y, Z</code>.
- الخوذة **نص واحد** على جهة <code dir="ltr">+X</code>، والباقي على الـ Mirror. نقاط خط النص <code dir="ltr">X = 0</code>.
- كلها **قبل** الـ Bevel.
- لا تكتب كل الأرقام. اكتب الحدود، والباقي ينلصق على القالب بـ Face Snap. فرق 2 ملم ما يضر.

## 1. القالب

عرض القالب وبدايته ونهايته عند كل ارتفاع. الزاوية: كم يميل الوجه عن خط النص. صفر يعني مدوّر، وأكبر يعني حاد.

| الارتفاع <code dir="ltr">Z</code> | نص العرض <code dir="ltr">X</code> | قدام <code dir="ltr">Y</code> | ورا <code dir="ltr">Y</code> | زاوية القدام |
|---|---|---|---|---|
| <code dir="ltr">2.020</code> | <code dir="ltr">0.000</code> | <code dir="ltr">-0.075</code> | <code dir="ltr">-0.075</code> | <code dir="ltr">0°</code> |
| <code dir="ltr">2.015</code> | <code dir="ltr">0.023</code> | <code dir="ltr">-0.112</code> | <code dir="ltr">-0.034</code> | <code dir="ltr">36°</code> |
| <code dir="ltr">2.005</code> | <code dir="ltr">0.047</code> | <code dir="ltr">-0.133</code> | <code dir="ltr">-0.008</code> | <code dir="ltr">32°</code> |
| <code dir="ltr">1.985</code> | <code dir="ltr">0.075</code> | <code dir="ltr">-0.156</code> | <code dir="ltr">0.012</code> | <code dir="ltr">27°</code> |
| <code dir="ltr">1.955</code> | <code dir="ltr">0.100</code> | <code dir="ltr">-0.180</code> | <code dir="ltr">0.025</code> | <code dir="ltr">25°</code> |
| <code dir="ltr">1.925</code> | <code dir="ltr">0.112</code> | <code dir="ltr">-0.198</code> | <code dir="ltr">0.029</code> | <code dir="ltr">25°</code> |
| <code dir="ltr">1.897</code> | <code dir="ltr">0.113</code> | <code dir="ltr">-0.209</code> | <code dir="ltr">0.025</code> | <code dir="ltr">28°</code> |
| <code dir="ltr">1.865</code> | <code dir="ltr">0.108</code> | <code dir="ltr">-0.213</code> | <code dir="ltr">0.025</code> | <code dir="ltr">31°</code> |
| <code dir="ltr">1.830</code> | <code dir="ltr">0.100</code> | <code dir="ltr">-0.205</code> | <code dir="ltr">0.029</code> | <code dir="ltr">33°</code> |
| <code dir="ltr">1.795</code> | <code dir="ltr">0.093</code> | <code dir="ltr">-0.190</code> | <code dir="ltr">0.034</code> | <code dir="ltr">35°</code> |
| <code dir="ltr">1.765</code> | <code dir="ltr">0.089</code> | <code dir="ltr">-0.176</code> | <code dir="ltr">0.037</code> | <code dir="ltr">37°</code> |
| <code dir="ltr">1.742</code> | <code dir="ltr">0.087</code> | <code dir="ltr">-0.166</code> | <code dir="ltr">0.048</code> | <code dir="ltr">38°</code> |
| <code dir="ltr">1.710</code> | <code dir="ltr">0.086</code> | <code dir="ltr">-0.152</code> | <code dir="ltr">0.048</code> | <code dir="ltr">38°</code> |

## 2. شبكة القناع (العين B)

10 أعمدة و8 صفوف. العمود 1 هو خط النص، والعمود 10 حافة القناع الخلفية. الصف 1 تحت خط الحاجب، والصف 8 خط الفك. الصفين 3 إلى 5 مع الأعمدة 3 إلى 6 هي حلقة العين.

| العمود | الصف 1 | الصف 2 | الصف 3 | الصف 4 | الصف 5 | الصف 6 | الصف 7 | الصف 8 |
|---|---|---|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.000, -0.209, 1.898</code> | <code dir="ltr">0.000, -0.210, 1.894</code> | <code dir="ltr">0.000, -0.212, 1.880</code> | <code dir="ltr">0.000, -0.212, 1.861</code> | <code dir="ltr">0.000, -0.206, 1.837</code> | <code dir="ltr">0.000, -0.195, 1.807</code> | <code dir="ltr">0.000, -0.181, 1.776</code> | <code dir="ltr">0.000, -0.166, 1.742</code> |
| 2 | <code dir="ltr">0.022, -0.194, 1.905</code> | <code dir="ltr">0.021, -0.197, 1.895</code> | <code dir="ltr">0.020, -0.198, 1.881</code> | <code dir="ltr">0.016, -0.201, 1.865</code> | <code dir="ltr">0.019, -0.196, 1.844</code> | <code dir="ltr">0.018, -0.186, 1.813</code> | <code dir="ltr">0.015, -0.173, 1.782</code> | <code dir="ltr">0.013, -0.159, 1.748</code> |
| 3 | <code dir="ltr">0.043, -0.178, 1.913</code> | <code dir="ltr">0.041, -0.182, 1.900</code> | <code dir="ltr">0.041, -0.181, 1.886</code> | <code dir="ltr">0.023, -0.196, 1.874</code> | <code dir="ltr">0.037, -0.183, 1.861</code> | <code dir="ltr">0.034, -0.178, 1.821</code> | <code dir="ltr">0.029, -0.166, 1.789</code> | <code dir="ltr">0.025, -0.154, 1.756</code> |
| 4 | <code dir="ltr">0.062, -0.160, 1.922</code> | <code dir="ltr">0.058, -0.167, 1.904</code> | <code dir="ltr">0.052, -0.170, 1.887</code> | محذوفة | <code dir="ltr">0.048, -0.173, 1.858</code> | <code dir="ltr">0.047, -0.168, 1.825</code> | <code dir="ltr">0.041, -0.159, 1.796</code> | <code dir="ltr">0.036, -0.149, 1.766</code> |
| 5 | <code dir="ltr">0.078, -0.140, 1.931</code> | <code dir="ltr">0.074, -0.151, 1.908</code> | <code dir="ltr">0.064, -0.159, 1.885</code> | محذوفة | <code dir="ltr">0.061, -0.160, 1.856</code> | <code dir="ltr">0.060, -0.158, 1.829</code> | <code dir="ltr">0.053, -0.151, 1.803</code> | <code dir="ltr">0.046, -0.145, 1.777</code> |
| 6 | <code dir="ltr">0.091, -0.117, 1.939</code> | <code dir="ltr">0.089, -0.132, 1.913</code> | <code dir="ltr">0.075, -0.146, 1.880</code> | <code dir="ltr">0.089, -0.123, 1.864</code> | <code dir="ltr">0.073, -0.146, 1.855</code> | <code dir="ltr">0.072, -0.145, 1.833</code> | <code dir="ltr">0.065, -0.142, 1.810</code> | <code dir="ltr">0.057, -0.139, 1.788</code> |
| 7 | <code dir="ltr">0.099, -0.092, 1.946</code> | <code dir="ltr">0.102, -0.106, 1.922</code> | <code dir="ltr">0.098, -0.116, 1.896</code> | <code dir="ltr">0.095, -0.116, 1.877</code> | <code dir="ltr">0.088, -0.125, 1.860</code> | <code dir="ltr">0.083, -0.130, 1.840</code> | <code dir="ltr">0.076, -0.132, 1.819</code> | <code dir="ltr">0.066, -0.133, 1.798</code> |
| 8 | <code dir="ltr">0.102, -0.065, 1.951</code> | <code dir="ltr">0.108, -0.079, 1.930</code> | <code dir="ltr">0.108, -0.090, 1.907</code> | <code dir="ltr">0.104, -0.098, 1.887</code> | <code dir="ltr">0.097, -0.107, 1.868</code> | <code dir="ltr">0.091, -0.115, 1.848</code> | <code dir="ltr">0.085, -0.121, 1.828</code> | <code dir="ltr">0.076, -0.125, 1.808</code> |
| 9 | <code dir="ltr">0.098, -0.038, 1.954</code> | <code dir="ltr">0.108, -0.052, 1.936</code> | <code dir="ltr">0.112, -0.065, 1.916</code> | <code dir="ltr">0.110, -0.077, 1.896</code> | <code dir="ltr">0.105, -0.090, 1.878</code> | <code dir="ltr">0.098, -0.101, 1.858</code> | <code dir="ltr">0.092, -0.109, 1.838</code> | <code dir="ltr">0.084, -0.116, 1.817</code> |
| 10 | <code dir="ltr">0.084, -0.014, 1.955</code> | <code dir="ltr">0.100, -0.025, 1.940</code> | <code dir="ltr">0.111, -0.040, 1.923</code> | <code dir="ltr">0.113, -0.056, 1.905</code> | <code dir="ltr">0.110, -0.073, 1.888</code> | <code dir="ltr">0.104, -0.088, 1.870</code> | <code dir="ltr">0.097, -0.099, 1.849</code> | <code dir="ltr">0.091, -0.105, 1.826</code> |

## 3. واقي الرقبة

العمود 1 يبدأ عند حافة القناع، والعمود 6 هو خط النص من ورا.

| العمود | الصف 1 | الصف 2 | الصف 3 | الصف 4 | الصف 5 | الصف 6 | الصف 7 | الصف 8 |
|---|---|---|---|---|---|---|---|---|
| 1 | <code dir="ltr">0.084, -0.014, 1.955</code> | <code dir="ltr">0.096, -0.028, 1.938</code> | <code dir="ltr">0.105, -0.041, 1.922</code> | <code dir="ltr">0.108, -0.056, 1.905</code> | <code dir="ltr">0.105, -0.073, 1.889</code> | <code dir="ltr">0.098, -0.087, 1.871</code> | <code dir="ltr">0.092, -0.098, 1.850</code> | <code dir="ltr">0.086, -0.103, 1.827</code> |
| 2 | <code dir="ltr">0.071, -0.001, 1.955</code> | <code dir="ltr">0.083, -0.009, 1.936</code> | <code dir="ltr">0.095, -0.016, 1.918</code> | <code dir="ltr">0.102, -0.027, 1.897</code> | <code dir="ltr">0.104, -0.039, 1.876</code> | <code dir="ltr">0.100, -0.052, 1.853</code> | <code dir="ltr">0.094, -0.063, 1.827</code> | <code dir="ltr">0.086, -0.073, 1.797</code> |
| 3 | <code dir="ltr">0.055, 0.009, 1.954</code> | <code dir="ltr">0.065, 0.005, 1.934</code> | <code dir="ltr">0.075, 0.002, 1.913</code> | <code dir="ltr">0.082, -0.004, 1.891</code> | <code dir="ltr">0.087, -0.012, 1.867</code> | <code dir="ltr">0.089, -0.020, 1.841</code> | <code dir="ltr">0.088, -0.029, 1.811</code> | <code dir="ltr">0.085, -0.041, 1.772</code> |
| 4 | <code dir="ltr">0.037, 0.017, 1.953</code> | <code dir="ltr">0.044, 0.016, 1.932</code> | <code dir="ltr">0.051, 0.014, 1.910</code> | <code dir="ltr">0.057, 0.011, 1.887</code> | <code dir="ltr">0.061, 0.007, 1.862</code> | <code dir="ltr">0.065, 0.005, 1.835</code> | <code dir="ltr">0.069, 0.002, 1.805</code> | <code dir="ltr">0.072, -0.003, 1.772</code> |
| 5 | <code dir="ltr">0.019, 0.022, 1.952</code> | <code dir="ltr">0.023, 0.022, 1.931</code> | <code dir="ltr">0.026, 0.021, 1.908</code> | <code dir="ltr">0.029, 0.019, 1.885</code> | <code dir="ltr">0.031, 0.018, 1.860</code> | <code dir="ltr">0.034, 0.021, 1.833</code> | <code dir="ltr">0.037, 0.023, 1.804</code> | <code dir="ltr">0.040, 0.024, 1.772</code> |
| 6 | <code dir="ltr">0.000, 0.026, 1.952</code> | <code dir="ltr">0.000, 0.026, 1.930</code> | <code dir="ltr">0.000, 0.024, 1.908</code> | <code dir="ltr">0.000, 0.022, 1.884</code> | <code dir="ltr">0.000, 0.022, 1.859</code> | <code dir="ltr">0.000, 0.026, 1.832</code> | <code dir="ltr">0.000, 0.030, 1.803</code> | <code dir="ltr">0.000, 0.033, 1.772</code> |

## 4. التاج

ثلاث حلقات من الحاجب لفوق، 15 نقطة في كل وحدة: 1 من قدام و15 من ورا. الحلقة 1 هي حافة التاج البارزة.

| النقطة | الحلقة 1 | الحلقة 2 | الحلقة 3 |
|---|---|---|---|
| 1 | <code dir="ltr">0.000, -0.213, 1.899</code> | <code dir="ltr">0.000, -0.193, 1.941</code> | <code dir="ltr">0.000, -0.169, 1.971</code> |
| 2 | <code dir="ltr">0.024, -0.198, 1.907</code> | <code dir="ltr">0.025, -0.181, 1.940</code> | <code dir="ltr">0.026, -0.160, 1.966</code> |
| 3 | <code dir="ltr">0.045, -0.182, 1.915</code> | <code dir="ltr">0.046, -0.168, 1.940</code> | <code dir="ltr">0.047, -0.150, 1.961</code> |
| 4 | <code dir="ltr">0.064, -0.163, 1.923</code> | <code dir="ltr">0.063, -0.153, 1.943</code> | <code dir="ltr">0.063, -0.139, 1.958</code> |
| 5 | <code dir="ltr">0.081, -0.143, 1.932</code> | <code dir="ltr">0.077, -0.137, 1.947</code> | <code dir="ltr">0.073, -0.131, 1.955</code> |
| 6 | <code dir="ltr">0.094, -0.119, 1.941</code> | <code dir="ltr">0.087, -0.118, 1.953</code> | <code dir="ltr">0.078, -0.117, 1.962</code> |
| 7 | <code dir="ltr">0.103, -0.093, 1.948</code> | <code dir="ltr">0.095, -0.094, 1.959</code> | <code dir="ltr">0.085, -0.096, 1.969</code> |
| 8 | <code dir="ltr">0.106, -0.065, 1.953</code> | <code dir="ltr">0.098, -0.069, 1.963</code> | <code dir="ltr">0.089, -0.071, 1.972</code> |
| 9 | <code dir="ltr">0.101, -0.037, 1.956</code> | <code dir="ltr">0.095, -0.043, 1.965</code> | <code dir="ltr">0.089, -0.047, 1.971</code> |
| 10 | <code dir="ltr">0.087, -0.012, 1.957</code> | <code dir="ltr">0.086, -0.021, 1.965</code> | <code dir="ltr">0.082, -0.026, 1.971</code> |
| 11 | <code dir="ltr">0.072, 0.001, 1.956</code> | <code dir="ltr">0.073, -0.007, 1.965</code> | <code dir="ltr">0.073, -0.014, 1.970</code> |
| 12 | <code dir="ltr">0.056, 0.012, 1.955</code> | <code dir="ltr">0.060, 0.002, 1.966</code> | <code dir="ltr">0.065, -0.009, 1.973</code> |
| 13 | <code dir="ltr">0.038, 0.019, 1.954</code> | <code dir="ltr">0.043, 0.010, 1.969</code> | <code dir="ltr">0.048, -0.003, 1.980</code> |
| 14 | <code dir="ltr">0.019, 0.024, 1.953</code> | <code dir="ltr">0.023, 0.015, 1.972</code> | <code dir="ltr">0.028, 0.000, 1.989</code> |
| 15 | <code dir="ltr">0.000, 0.028, 1.952</code> | <code dir="ltr">0.000, 0.019, 1.975</code> | <code dir="ltr">0.000, 0.004, 1.996</code> |

الباقي شبكة 6 في 4 تسد الفتحة بين الحلقة 3 وخط النص. الجهة القريبة من الأذن هي نقاط الحلقة 3 من 5 إلى 11. كل اللي داخلها ينلصق على القالب لحاله. نقاط خط النص فوق:

<code dir="ltr">0.000, -0.213, 1.899</code> ، <code dir="ltr">0.000, -0.193, 1.941</code> ، <code dir="ltr">0.000, -0.169, 1.971</code> ، <code dir="ltr">0.000, -0.144, 1.996</code> ، <code dir="ltr">0.000, -0.113, 2.015</code> ، <code dir="ltr">0.000, -0.078, 2.020</code> ، <code dir="ltr">0.000, -0.049, 2.017</code> ، <code dir="ltr">0.000, -0.020, 2.011</code> ، <code dir="ltr">0.000, 0.004, 1.996</code> ، <code dir="ltr">0.000, 0.019, 1.975</code> ، <code dir="ltr">0.000, 0.028, 1.952</code>

## 5. العيون الثلاث

المركز لكل الأشكال: <code dir="ltr">X 0.058, Z 1.869</code>. نص الطول <code dir="ltr">0.0225</code>. نفس المساحة للكل.

**الشق** (الفتحة في الخوذة)، 10 نقاط من الزاوية الداخلية ثم الجفن العلوي ثم الزاوية الخارجية ثم السفلي:

| النقطة | A | B | C |
|---|---|---|---|
| الزاوية الداخلية | <code dir="ltr">0.037, -0.183, 1.854</code> | <code dir="ltr">0.032, -0.188, 1.873</code> | <code dir="ltr">0.032, -0.187, 1.863</code> |
| فوق 1 | <code dir="ltr">0.041, -0.180, 1.864</code> | <code dir="ltr">0.041, -0.180, 1.877</code> | <code dir="ltr">0.039, -0.181, 1.871</code> |
| فوق 2 | <code dir="ltr">0.046, -0.174, 1.872</code> | <code dir="ltr">0.051, -0.170, 1.878</code> | <code dir="ltr">0.048, -0.173, 1.876</code> |
| فوق 3 | <code dir="ltr">0.055, -0.166, 1.878</code> | <code dir="ltr">0.061, -0.160, 1.877</code> | <code dir="ltr">0.058, -0.163, 1.878</code> |
| فوق 4 | <code dir="ltr">0.065, -0.156, 1.881</code> | <code dir="ltr">0.071, -0.149, 1.872</code> | <code dir="ltr">0.069, -0.152, 1.877</code> |
| الزاوية الخارجية | <code dir="ltr">0.074, -0.148, 1.884</code> | <code dir="ltr">0.079, -0.138, 1.866</code> | <code dir="ltr">0.078, -0.141, 1.875</code> |
| تحت 4 | <code dir="ltr">0.069, -0.151, 1.876</code> | <code dir="ltr">0.070, -0.149, 1.864</code> | <code dir="ltr">0.071, -0.149, 1.870</code> |
| تحت 3 | <code dir="ltr">0.063, -0.157, 1.867</code> | <code dir="ltr">0.060, -0.161, 1.865</code> | <code dir="ltr">0.061, -0.159, 1.865</code> |
| تحت 2 | <code dir="ltr">0.055, -0.165, 1.862</code> | <code dir="ltr">0.049, -0.171, 1.866</code> | <code dir="ltr">0.051, -0.169, 1.863</code> |
| تحت 1 | <code dir="ltr">0.046, -0.175, 1.858</code> | <code dir="ltr">0.040, -0.180, 1.869</code> | <code dir="ltr">0.042, -0.179, 1.863</code> |

**العين نفسها** أصغر: الشق أعلى منها بـ 30 %. ونازلة جواه <code dir="ltr">1.2 mm</code>. حدودها:

| النقطة | A | B | C |
|---|---|---|---|
| الزاوية الداخلية | <code dir="ltr">0.039, -0.182, 1.856</code> | <code dir="ltr">0.033, -0.186, 1.873</code> | <code dir="ltr">0.034, -0.186, 1.864</code> |
| فوق 1 | <code dir="ltr">0.042, -0.178, 1.864</code> | <code dir="ltr">0.042, -0.179, 1.876</code> | <code dir="ltr">0.041, -0.179, 1.870</code> |
| فوق 2 | <code dir="ltr">0.047, -0.173, 1.871</code> | <code dir="ltr">0.051, -0.170, 1.877</code> | <code dir="ltr">0.048, -0.172, 1.874</code> |
| فوق 3 | <code dir="ltr">0.055, -0.165, 1.876</code> | <code dir="ltr">0.060, -0.160, 1.875</code> | <code dir="ltr">0.058, -0.163, 1.876</code> |
| فوق 4 | <code dir="ltr">0.065, -0.157, 1.880</code> | <code dir="ltr">0.069, -0.151, 1.871</code> | <code dir="ltr">0.068, -0.153, 1.876</code> |
| الزاوية الخارجية | <code dir="ltr">0.072, -0.150, 1.883</code> | <code dir="ltr">0.077, -0.141, 1.866</code> | <code dir="ltr">0.076, -0.143, 1.875</code> |
| تحت 4 | <code dir="ltr">0.067, -0.153, 1.876</code> | <code dir="ltr">0.069, -0.151, 1.865</code> | <code dir="ltr">0.069, -0.151, 1.870</code> |
| تحت 3 | <code dir="ltr">0.062, -0.158, 1.869</code> | <code dir="ltr">0.059, -0.161, 1.866</code> | <code dir="ltr">0.060, -0.160, 1.867</code> |
| تحت 2 | <code dir="ltr">0.054, -0.166, 1.863</code> | <code dir="ltr">0.050, -0.171, 1.867</code> | <code dir="ltr">0.051, -0.169, 1.865</code> |
| تحت 1 | <code dir="ltr">0.046, -0.174, 1.859</code> | <code dir="ltr">0.041, -0.179, 1.869</code> | <code dir="ltr">0.042, -0.178, 1.864</code> |

الصف الأوسط بين الجفنين يطلع لقدام <code dir="ltr">1.5 mm</code>. عمق الشق <code dir="ltr">8.5 mm</code>.

## 6. المقبس

- المركز على الجمجمة: <code dir="ltr">0.061, -0.047, 1.995</code>
- اتجاه القرن (محور المقبس): <code dir="ltr">0.508, 0.501, 0.700</code>
- نصف القطر من برّا <code dir="ltr">35.0 mm</code>، وسماكة الجدار <code dir="ltr">4.5 mm</code>، والحافة فوق الجمجمة <code dir="ltr">8.0 mm</code>، والقاع تحت الحافة <code dir="ltr">10.0 mm</code>.

الثمان نقاط على الجمجمة:

<code dir="ltr">0.080, -0.073, 1.980</code> ، <code dir="ltr">0.087, -0.047, 1.972</code> ، <code dir="ltr">0.075, -0.023, 1.974</code> ، <code dir="ltr">0.054, -0.014, 1.985</code> ، <code dir="ltr">0.036, -0.023, 2.001</code> ، <code dir="ltr">0.031, -0.049, 2.011</code> ، <code dir="ltr">0.041, -0.074, 2.008</code> ، <code dir="ltr">0.061, -0.084, 1.995</code>

## 7. القرن اليسار

خط النص لكل فرع. نقطة واحدة لكل Control Point، والسمك هو **القطر** عند البداية.

| الفرع | القطر عند البداية | النقاط بالترتيب |
|---|---|---|
| الساق <code dir="ltr">beam</code> | <code dir="ltr">5.7 cm</code> | <code dir="ltr">0.048, -0.060, 1.977</code> ، <code dir="ltr">0.097, -0.013, 2.037</code> ، <code dir="ltr">0.167, 0.049, 2.076</code> ، <code dir="ltr">0.246, 0.127, 2.084</code> ، <code dir="ltr">0.301, 0.197, 2.123</code> ، <code dir="ltr">0.316, 0.224, 2.167</code> ، <code dir="ltr">0.283, 0.217, 2.210</code> |
| العلوي <code dir="ltr">upper</code> | <code dir="ltr">4.5 cm</code> | <code dir="ltr">0.197, 0.084, 2.079</code> ، <code dir="ltr">0.234, 0.150, 2.146</code> ، <code dir="ltr">0.246, 0.185, 2.224</code> ، <code dir="ltr">0.222, 0.157, 2.286</code> ، <code dir="ltr">0.160, 0.098, 2.326</code> |
| الأوسط <code dir="ltr">middle</code> | <code dir="ltr">4.1 cm</code> | <code dir="ltr">0.164, 0.047, 2.076</code> ، <code dir="ltr">0.197, 0.078, 2.142</code> ، <code dir="ltr">0.181, 0.066, 2.212</code> ، <code dir="ltr">0.124, 0.010, 2.254</code> |
| الداخلي <code dir="ltr">inner</code> | <code dir="ltr">3.5 cm</code> | <code dir="ltr">0.108, -0.004, 2.044</code> ، <code dir="ltr">0.129, 0.010, 2.093</code> ، <code dir="ltr">0.124, -0.008, 2.146</code> ، <code dir="ltr">0.090, -0.039, 2.181</code> |
| الشوكة <code dir="ltr">spur</code> | <code dir="ltr">2.9 cm</code> | <code dir="ltr">0.136, 0.022, 2.062</code> ، <code dir="ltr">0.167, 0.049, 2.049</code> ، <code dir="ltr">0.197, 0.075, 2.037</code> |

حلقات الساق بعد البناء، 6 نقاط لكل حلقة:

| الحلقة | المركز | القطر | ملاحظة |
|---|---|---|---|
| 1 | <code dir="ltr">0.061, -0.048, 1.994</code> | <code dir="ltr">5.7 cm</code> | القاعدة، على قاع المقبس |
| 2 | <code dir="ltr">0.068, -0.040, 2.004</code> | <code dir="ltr">6.3 cm</code> | الحلقة العريضة فوق الحافة |
| 3 | <code dir="ltr">0.089, -0.020, 2.029</code> | <code dir="ltr">5.0 cm</code> |  |
| 4 | <code dir="ltr">0.098, -0.012, 2.037</code> | <code dir="ltr">4.9 cm</code> | حد الفرع <code dir="ltr">inner</code> |
| 5 | <code dir="ltr">0.118, 0.005, 2.052</code> | <code dir="ltr">4.7 cm</code> | حد الفرع <code dir="ltr">inner</code> |
| 6 | <code dir="ltr">0.128, 0.014, 2.058</code> | <code dir="ltr">4.5 cm</code> | حد الفرع <code dir="ltr">spur</code> |
| 7 | <code dir="ltr">0.148, 0.031, 2.068</code> | <code dir="ltr">4.3 cm</code> | حد الفرع <code dir="ltr">spur</code> وحد الفرع <code dir="ltr">middle</code> |
| 8 | <code dir="ltr">0.182, 0.062, 2.079</code> | <code dir="ltr">3.9 cm</code> | حد الفرع <code dir="ltr">middle</code> وحد الفرع <code dir="ltr">upper</code> |
| 9 | <code dir="ltr">0.215, 0.094, 2.080</code> | <code dir="ltr">3.5 cm</code> | حد الفرع <code dir="ltr">upper</code> |
| 10 | <code dir="ltr">0.234, 0.115, 2.081</code> | <code dir="ltr">3.2 cm</code> |  |
| 11 | <code dir="ltr">0.253, 0.135, 2.087</code> | <code dir="ltr">3.0 cm</code> |  |
| 12 | <code dir="ltr">0.270, 0.156, 2.096</code> | <code dir="ltr">2.7 cm</code> |  |
| 13 | <code dir="ltr">0.285, 0.176, 2.108</code> | <code dir="ltr">2.5 cm</code> |  |
| 14 | <code dir="ltr">0.299, 0.196, 2.121</code> | <code dir="ltr">2.2 cm</code> |  |
| 15 | <code dir="ltr">0.312, 0.213, 2.140</code> | <code dir="ltr">2.0 cm</code> |  |
| 16 | <code dir="ltr">0.317, 0.223, 2.165</code> | <code dir="ltr">1.7 cm</code> |  |
| 17 | <code dir="ltr">0.303, 0.222, 2.189</code> | <code dir="ltr">1.5 cm</code> |  |

عدد حلقات الفروع: <code dir="ltr">upper</code> <code dir="ltr">8</code> ، <code dir="ltr">middle</code> <code dir="ltr">7</code> ، <code dir="ltr">inner</code> <code dir="ltr">6</code> ، <code dir="ltr">spur</code> <code dir="ltr">2</code>. قطر الرأس قبل النهاية المدببة <code dir="ltr">1.5 cm</code>.

</div>
