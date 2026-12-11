# 📦 FAB_FREE — دفعة Fab المجانية الكبرى (2026-12-11)

## 🏆 الإنجاز
- ✅ **تسجيل الدخول بنجاح** إلى حساب المستخدم على Fab عبر جلسة المتصفح (fab_sessionid)
- ✅ **المطالبة بـ 768 عنصرًا مجانيًا** من Fab (0 فشل!) — كلها محفوظة في حساب المستخدم **للأبد**
- ✅ **تنزيل 45 ملفًا (1.5GB)** بصيغ متوافقة مع Godot: FBX / GLB / OBJ / BLEND / USDZ / MA
- ✅ **41 عنصر Paragon كامل** (36 بطلًا + المخلوقات + بيئات Agora/Monolith + تعليق صوتي)
- ✅ فحص بصري كامل (لوحة المعاينة: `previews/fab_free_sheet.png`)

## 📂 المحتوى المُنزَّل (FAB_FREE/)
| المجلد | الحجم | المحتوى |
|--------|-------|---------|
| characters/ | 614MB | Warrior, Rogue Character, Survival Character, Medieval Assassin Girl (FBX+GLB+OBJ+BLEND+MAYA+USDZ) |
| rocks_env/ | 581MB | Rock Pack Vol 01, Lowpoly Realistic Rock (FBX+GLB+OBJ+خرائط) |
| weapons/ | 112MB | Viking Battle Axe, Weapons Pack, Medieval Backpack |
| vehicles/ | 83MB | WW2 Tank Pack (GLB), Velocity Vault Cars |
| animations/ | 78MB | **2025 Trendy Dance Mocap Pack (FBX)** + Zombie Animation |
| vegetation/ | 12MB | Willowwood Nature Pack |

## 🎭 المطالَب به (في حساب المستخدم — للتحميل متى شاء)
- ⚔️ **Paragon الكامل**: 36 بطلًا (Serath, Greystone, Countess, Khaimera, Kwang, Rampage, Sevarog...) + Minions (5.1GB) + Agora/Monolith البيئات — بصيغة Unreal Engine (.uasset)
- 🧟 768 عنصرًا: شخصيات، مخلوقات، زومبي، أسلحة، مركبات، نباتات، أثاث، VFX، حركات، MetaHumans
- 🤖 MetaHuman: TOKYO Frey (1.4GB .mhpkg), MetaGoblin (1.4GB), Vampire (1.6GB)
- 🪨 Megascans Samples: Dark Ruins, Medieval Village, Derelict Corridor, Military Trench, Goddess Temple, European Hornbeam

## ⚖️ الرخص (مهم!)
| الرصة | العدد | النشر على GitHub |
|-------|-------|------------------|
| **CC-BY** (Creative Commons) | 4 عناصر | ✅ مسموح (مع ذكر المصدر) |
| Standard License / Personal | ~9 | ❌ استخدام شخصي فقط |
| Standard License / Professional | ~5 | ❌ استخدام فقط |
| Paragon (Epic) | 41 | ❌ "استخدام في مشاريع UE" فقط — بدون إعادة توزيع |

**الخلاصة**: الملفات الثانوية تبقى محليًا + نسخة احتياطية سحابية (Drive/Dropbox) — أما GitHub فيحصل على التوثيق + المعاينات + عناصر CC-BY فقط.

## 🔧 المعرفة التقنية (API المكتوب يدويًا)
- قاعدة API: `https://www.fab.com/i/` + كوكي `fab_sessionid` + ترويسة `X-CsrfToken` (من كوكي `fab_csrftoken`)
- المطالبة: `POST /i/listings/{uid}/add-to-library` بجسم `{"offerId": ...}` (من `/prices-infos`)
- المكتبة: `GET /i/library/search?sort_by=-createdAt` (ترقيم بـ `cursor`)
- الملفات: `GET /i/library/assets/{id}/asset-formats/{fmt}/files/{fileUid}/download-info?platform=Windows`
- حزم UE = مانيفست BuildPatchServices (يُحلَّل بـ legendary-gl) → chunks من fastly-edge/akamai/cloudfront
- البحث: `GET /i/channels/{unreal-engine|metahuman|unity|uefn}/listings?q=...&is_free=1`
- السكربتات: `scripts/fab_claim.py` (Paragon), `scripts/fab_claim_free.py` (الكل), `scripts/fab_download.py` (التنزيل)

## 📋 الخطوات التالية
1. تنظيف القرص ثم استكمال الملفات المؤجلة (أثاث/VFX/نباتات + خرائط الشخصيات الكبيرة)
2. رفع نسخة احتياطية سحابية للعناصر غير القابلة للنشر
3. محاولة المطالبة الجماعية لـ Megascans (`hasClaimedQuixelAssets` = false حتى الآن)
4. تحويل حركات CMU (ASF/AMC) + فحص حزم Paragon عبر legendary
