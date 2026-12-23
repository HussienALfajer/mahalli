# ابنِ «محلّي» على فحوص تُشغَّل لا على وعود

أفضل طريقة موثّقة اليوم لبناء «محلّي» عبر Claude Code هي أن تنتهي كل وحدة عمل بفحص يشغّله Claude نفسه ويعود بنجاح أو فشل مع دليل، وأن تُحفظ حالة المشروع في ملفات وفي git لا في المحادثة، وأن يراجع كل تغيير سياقٌ جديد لم يشاهد كتابته، وأن يبقى التوقيع على ما لا يُعكس بيدك. هذه الأربعة، مع طلب واضح الهدف والنطاق، هي ما بقي ثابتًا في إرشادات Anthropic من 2025 إلى كانون الأول 2026. ما عداها تقول Anthropic صراحةً إنه يتغير مع كل نموذج، وقد نشرت جدولًا بعنوان «ما يمكنك التوقف عنه» يُسقط الحروف الكبيرة وعبارات «فكّر بعمق» و«لا تتوقف» ووصف المعمارية في CLAUDE.md. النموذج الرئيسي Claude Opus 5.6 (صدر في 21 كانون الأول 2026) يُشغَّل عند effort `medium` لعمل الميزات اليومي و`high` حيث تكثر الحالات الطرفية، وتبقى النماذج الأخرى لأدوار محددة: Haiku 5.5 للاستكشاف والقراءة، Sonnet 5.6 للتعديلات الآلية المحددة، Fable 5.2 حين يقصّر Opus 5.6 عند effort أعلى فقط. ملفات المشروع تتبع المنطق نفسه: CLAUDE.md دون 200 سطر يحمل ما لا تكشفه الشيفرة، وقواعد محصورة بالمسار، وما لا يقبل استثناء (الترحيلات المنشورة، دفتر القيود، اختبارات القبول، مفاتيح التوقيع) يذهب إلى hooks وقواعد deny لأن CLAUDE.md إرشاد لا إلزام. على Windows 11 تنقص طبقة حماية كاملة، فعزل أوامر الصدفة (sandbox) يعمل على macOS و Linux و WSL2 فقط بحسب أقوى ما قُرئ. ويُقرأ هذا كله مع ثلاثة تحفظات: Opus 5.6 عمره يومان عند كتابة التقرير وكل أرقامه من Anthropic نفسها، وبعض الصفحات قُرئ عبر أداة جلب تلخّص النص، ولا يوجد إرشاد من Anthropic للتحقق الآلي من تطبيقات Android و Windows الأصلية ولا لمواءمة واجهة عربية مع وثائق إنجليزية، فكل ما يخص هذين الموضوعين هنا استنتاج.

## ما طُبّق من هذا التقرير في مستودع «محلّي»

هذا التقرير بحث وتوصيات. بعد كتابته أُعدّ المستودع فعلًا، وفي مواضع قليلة اختلف التطبيق عن مسودات الباحثين الواردة أدناه. حيث يختلف الاسم فالمعتمد هو ما في المستودع، والقوالب السبعة في قسم الطلبات عُدّلت لتطابقه.

| ما يقترحه التقرير | ما في المستودع فعلًا |
|---|---|
| ملف واحد `docs/product/features.json` يحمل تعريف الميزة وحالتها | ثلاثة بيوت: تعريف كل ميزة في جدول ملف قسمها داخل `docs/product/modules/`، وبصمة النطاق المعتمد في `docs/product/catalogue.lock.json` (أي تغيير في النطاق يُفشل الفحص حتى توافق عليه)، وحالة التسليم في `docs/progress/feature-status.json` |
| «نحو مئتي ميزة» | 175 ميزة بالعدّ: 108 في الإصدار الأول، 55 في الثاني، 12 لاحقًا |
| `scripts/verify fast` و `scripts/verify full` و `scripts/dev` | أمر واحد الآن: `node scripts/verify.mjs`. أوامر البناء والاختبار والتشغيل تُضاف إليه بعد اختيار التقنية |
| الوكيل `.claude/agents/reviewer.md` | `.claude/agents/spec-reviewer.md` |
| مسودة hook بـ PowerShell لحماية المسارات (غير مجرَّبة) | حماية المسارات بقواعد deny في `.claude/settings.json`، و hook واحد بـ Node هو `.claude/hooks/guard-git.mjs` يمنع الـ commit على `main` والدفع القسري، وآخر عند `Stop` يشغّل الفحص. الاختبار الذاتي: `node .claude/hooks/guard-git.mjs --self-test` |
| خمس قواعد مسار للشيفرة (المال، المزامنة، RTL، الترحيلات، الاختبارات) | ثلاث قواعد للوثائق الآن (النطاق، المواصفات، القرارات). قواعد الشيفرة تُكتب بعد اختيار التقنية، ومضمونها محفوظ في `docs/architecture/drivers.md` |
| مهارات `start-session` و `write-spec` و `close-slice` و `new-migration` و `release` | الثلاث الأولى موجودة. `new-migration` و `release` بعد اختيار التقنية |
| `REVIEW.md` و `.worktreeinclude` و `docs/architecture/overview.md` و `data-model.md` و `sync.md` | لم تُنشأ: مكانها بعد قرارات التقنية وأول شيفرة |
| المحطات M0a إلى M0c ثم M1 | في `docs/roadmap/roadmap.md`، مع ترتيب بناء مقترح للإصدار الأول من M1 إلى M7 |

## خمسة ثوابت، وكل ما عداها يُعاد اختباره مع كل نموذج

**كيف يُقرأ هذا التقرير.** كل جملة يتبعها رابط إلى code.claude.com أو platform.claude.com أو anthropic.com أو claude.com هي قول Anthropic. ما وُسم «استنتاج» هو تركيب الباحثين من تلك الأقوال على حالة «محلّي»، ولا تقوله Anthropic بهذا النص. ما وُسم «طرف ثالث» مصدره خارج Anthropic. وعبارة «كما نُقل» تعني أن الصفحة قُرئت عبر أداة جلب تلخّص النص بنموذج صغير، فالمضمون موثوق والصياغة الحرفية غير مضمونة. تاريخ البحث 22 و23 كانون الأول 2026، وأرقام الإصدارات المذكورة هي ما تذكره الوثائق نفسها (تصل إلى Claude Code v2.1.354).

صفحة أفضل الممارسات الحالية لم تعد قائمة طقوس. تبدأ بأن أول طلب عادي في جلسة جديدة «يفعل الصواب في معظم الحالات دون أي إعداد»، ثم تشخّص الجلسة السيئة بأربعة أسباب فقط: Claude بنى شيئًا غير ما في ذهنك أو يعيد اكتشاف الحقيقة نفسها كل جلسة (معلومة ناقصة)، أو قال إنه انتهى ولم ينتهِ لأنه لا يملك وسيلة لفحص عمله، أو فعل ما يجب ألا يحدث أبدًا في هذا المستودع (قاعدة كانت تحتاج إلزامًا لا طلبًا)، أو أصاب لكن بكلفة وقت ورموز وطلبات إذن أكبر من المهمة ([Best practices](https://code.claude.com/docs/en/best-practices)). لكل سبب علاج واحد: أخبره بما لا يراه، أعطه فحصًا يشغّله، افرض ما لا استثناء له، وغيّر الإعداد الافتراضي حين يكلّف أكثر مما ينبغي. هذا الإطار الرباعي هو ما يُبنى عليه بقية التقرير.

التمييز الحاسم في الصفحة نفسها هو بين تعليمة غير حتمية وتعليمة حتمية. الطلب و CLAUDE.md والمهارة (skill) كلها غير حتمية: «لا ضمان أن يتبعها». الـ hook وقاعدة deny والإعداد المُدار حتمية: تُطبَّق «كل مرة مهما قرر النموذج». والقاعدة العملية: **إن كنت تزيد التشديد على سطر في CLAUDE.md وما زال Claude يخطئه، فمكان السطر hook؛ وإن كانت عندك hooks لأشياء هي مجرد تفضيلات فاحذفها**، وأبقِ المجموعة المفروضة صغيرة لأن كل hook وكل قاعدة deny سيعمل أحيانًا في غير موضعه؛ «إن وجدت عندك أربعين منها فمعظمها تفضيلات» ([Best practices](https://code.claude.com/docs/en/best-practices)).

ما تغيّر بين 2025 و2026 يؤكد أن معظم النصائح مؤقتة. مقال «Claude Code: Best practices for agentic coding» (18 نيسان 2025) يحمل منذ 26 كانون الثاني 2026 إشعارًا بأنه لم يعد يُحدَّث ([المقال القديم](https://www.anthropic.com/research/claude-code-best-practices))، وعنوانه الهندسي يحوّل إلى صفحة الوثائق. وفي تجارب Anthropic على بناء تطبيقات كاملة أُزيلت مع كل نموذج أجزاء من العُدّة: إعادة ضبط السياق أُسقطت مع Opus 4.5، وتقسيم العمل إلى دورات قصيرة أُسقط مع Opus 4.6، وبقي المخطِّط وملفات الحالة ومقيِّم مستقل للعمل الذي يقع على حافة قدرة النموذج؛ والخلاصة المعلنة أن «كل مكوّن في العُدّة يرمّز افتراضًا عمّا لا يستطيعه النموذج وحده» وأن هذه الافتراضات تتقادم ([Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)). استنتاج الباحثين: اللبّ الثابت خمسة أشياء (هدف وتعريف إنجاز واضحان، فحص قابل للتشغيل مع دليل، حالة خارجية في ملفات و git، مراجعة بسياق جديد، توقيع بشري على ما لا يُعكس)، وكل ما سواها في هذا التقرير، وخصوصًا ما يتعلق بصياغة التعليمات ومستوى effort، يُعاد اختباره عند كل ترقية نموذج.

## مجموعة الملفات: فهرس قصير يُحمَّل دائمًا، وبيت واحد لكل حقيقة

نموذج Anthropic ثلاث طبقات. الأولى ملف صغير يُحمَّل في كل جلسة ويحمل الحقائق اللازمة دائمًا مع مؤشرات إلى غيره. الثانية طبقات عند الطلب: قواعد محصورة بالمسار تُحمَّل حين يقرأ Claude أو يعدّل ملفًا مطابقًا، وملفات CLAUDE.md في المجلدات الفرعية، ومهارات لا يُحمَّل منها إلا الاسم والوصف حتى تُستدعى. الثالثة ملفات عادية يقرؤها Claude حين يحتاجها ويهتدي إليها بأسمائها الوصفية ([How Claude remembers your project](https://code.claude.com/docs/en/memory)؛ [Extend Claude Code](https://code.claude.com/docs/en/features-overview)). السبب ليس ضيق النافذة، فمعظم النماذج الحالية نافذتها مليون رمز، وإنما أن كل سطر في CLAUDE.md «يأخذ شيئًا من انتباه Claude في كل مهمة، سواء أكان ذا صلة أم لا» ([Best practices](https://code.claude.com/docs/en/best-practices)).

الجدول التالي هو المجموعة المقترحة لـ«محلّي». آليات التحميل والحدود الرقمية من وثائق Anthropic؛ اختيار الملفات وأسماؤها ومحتواها استنتاج الباحثين.

| الملف | وظيفته | متى يُنشأ | السند |
|---|---|---|---|
| `CLAUDE.md` | أوامر الفحص، ثوابت المنتج التي لا تكشفها الشيفرة، بروتوكول الجلسة، خريطة وثائق بمسارات عادية. دون 200 سطر | اليوم الأول | الحدّ والمحتوى: Anthropic. البنود: استنتاج |
| `.claude/settings.json` | أذونات deny و ask و allow، الـ hooks، `effortLevel` للمشروع. يُرفع إلى git | اليوم الأول | Anthropic |
| `.claude/settings.local.json` و `CLAUDE.local.md` | تفضيلاتك على هذا الجهاز. تُضاف إلى `.gitignore` | عند الحاجة | Anthropic |
| `.claude/rules/*.md` مع `paths:` | قاعدة واحدة لكل ملف: المال، المزامنة، RTL والنصوص، الترحيلات، الاختبارات | بعد وجود الشيفرة | الآلية: Anthropic. المواضيع: استنتاج |
| `.claude/skills/<name>/SKILL.md` | إجراءات متكررة: بدء الجلسة، كتابة مواصفة، إغلاق شريحة، ترحيل جديد، إصدار | حين يتكرر الطلب نفسه | Anthropic |
| `.claude/agents/reviewer.md` | مراجِع للقراءة فقط (`tools: Read, Grep, Glob`) يقارن التغيير بالمواصفة | مع أول شريحة | مثال Anthropic الرسمي |
| `.claude/hooks/` | سكربتات PowerShell أو Node للبوابات الحتمية | بعد اختيار التقنية | الآلية: Anthropic. السكربتات: عمل أصلي |
| `REVIEW.md` | قواعد المراجعة فقط: ما معنى «مهم» هنا، وما يُفحص دائمًا | مع أول شيفرة مال | Anthropic |
| `GLOSSARY.md` | مصطلح إنجليزي معتمد، النص العربي في الواجهة، المعرّف في الشيفرة، التعريف، ما يُتجنَّب | اليوم الأول | طرف ثالث + استنتاج |
| `docs/product/brief.md` | من المستخدم، ما المشكلة، المبادئ، ما ليس هدفًا. صفحة أو صفحتان | الجلسة صفر | استنتاج |
| `docs/product/modules/NN-<module>.md` | قواعد العمل الدائمة لكل قسم من الأقسام الثمانية عشر | الجلسة صفر، ويكبر مع الشرائح | استنتاج |
| `docs/product/features.json` | الميزات الـ175: المعرّف، القسم، المرحلة، درجة السند، الاعتماديات، الحالة | الجلسة صفر | صيغة JSON: Anthropic. الحقول: استنتاج |
| `docs/product/constraints.md` | القيود السورية كقرارات مرقّمة مقبولة (C-01…) | الجلسة صفر | استنتاج |
| `docs/product/open-questions.md` | الأسئلة التي تنتظر تأكيدًا ميدانيًا (Q-01…) مع افتراض عمل وحاجز تصميم | الجلسة صفر | استنتاج |
| `docs/architecture/drivers.md` | الصفات المطلوبة والقيود الصلبة، دون أي تقنية | اليوم الأول | استنتاج |
| `docs/architecture/overview.md` و `data-model.md` و `sync.md` | مخطط C4 (السياق والحاويات)، الكيانات وأنواع المال والوقت، بروتوكول المزامنة | بعد قرارات التقنية | طرف ثالث + استنتاج |
| `docs/decisions/NNNN-*.md` | قرار واحد لكل ملف بصيغة MADR، لا يُعدَّل بعد قبوله | يبدأ بقرارات التقنية | طرف ثالث |
| `docs/roadmap/roadmap.md` | المراحل الثلاث ثم المحطات ثم الشرائح مرتبة | الجلسة صفر | استنتاج |
| `docs/specs/_template.md` و `S-NNN-*.md` | مواصفة لكل شريحة عمودية، تُكتب قبل بنائها مباشرة | تباعًا | Anthropic (SPEC.md) + طرف ثالث (الحقول) |
| `docs/progress/STATUS.md` و `log.md` | الحالة الراهنة في أقل من 60 سطرًا تُعاد كتابتها كل جلسة؛ وسجل يُلحَق به فقط | الجلسة صفر | الفكرة: Anthropic. التقسيم: استنتاج |
| `scripts/verify` و `scripts/dev` | أمر واحد للفحص السريع، وآخر للكامل، وآخر للتشغيل | بعد اختيار التقنية | Anthropic |
| `.worktreeinclude` و `.gitignore` | نسخ ملفات البيئة المحلية إلى كل worktree؛ واستثناء `.claude/worktrees/` | اليوم الأول | Anthropic |

ثلاثة ملفات لا تلزم في البداية. `AGENTS.md` يقرؤه Claude Code منذ v2.1.277 فقط حين لا يوجد CLAUDE.md، فمطوّر منفرد يستخدم Claude Code وحده لا يحتاجه ([Memory](https://code.claude.com/docs/en/memory)). `.mcp.json` يُضاف حين تجد نفسك تنسخ بيانات من أداة خارجية إلى المحادثة، لا قبل ذلك ([Extend Claude Code](https://code.claude.com/docs/en/features-overview)). والـ plugin لتقاسم الإعداد بين أكثر من مستودع، ومستودع واحد يكفيه مجلد `.claude/` ([Plugins](https://code.claude.com/docs/en/plugins/overview)).

### CLAUDE.md يحمل ما لا تكشفه الشيفرة فقط

قاعدة Anthropic: «اكتب فقط ما لا يستطيع Claude إيجاده بقراءة المستودع، أو ما سيضيّع وقتًا في إعادة اكتشافه كل جلسة»، واختبارها سؤالان: هل يجده بقراءة الشيفرة؟ وهل سيذهب فعلًا ليبحث؟ إن كان الجوابان نعم فاتركه. ما يستحق الكتابة أربعة أصناف: أوامر الاختبار وفحص الأنواع و lint بنصها وكيف يُشغَّل ملف اختبار واحد، المواضع التي تضلّل فيها الشيفرة، القرارات غير الموجودة في المستودع، وكل ما اضطررت إلى تصحيحه مرتين. وتصف الصفحة أمر تشغيل الفحص بأنه «أنفع سطر في CLAUDE.md» ([Best practices](https://code.claude.com/docs/en/best-practices)). الحدّ المستهدف **أقل من 200 سطر**، لأن الملفات الأطول «تستهلك سياقًا أكثر وتُضعف الالتزام» ([Memory](https://code.claude.com/docs/en/memory)).

أربع حقائق تقنية تحدد شكل الملف. المحتوى يصل إلى النموذج كرسالة مستخدم بعد موجِّه النظام، فهو سياق يُقرأ لا إعداد يُفرض. الاستيراد بـ `@path` لا يوفّر سياقًا لأن الملف المستورد يُحمَّل كاملًا مع CLAUDE.md، فخريطة الوثائق تُكتب مسارات بين علامتي `` ` `` لا استيرادات. تعليقات HTML على مستوى الفقرة تُحذف قبل التحميل، فهي مكان مجاني لملاحظات الصيانة. وبعد `/compact` يُعاد قراءة CLAUDE.md الجذر من القرص، أما التعليمات التي قيلت في المحادثة فقط فتضيع ([Memory](https://code.claude.com/docs/en/memory)).

في هذه النقطة تعارض داخل مواد Anthropic نفسها يجب أن تعرفه. صفحة أفضل الممارسات تضع «صِف معماريتك وتخطيط ملفاتك في CLAUDE.md» ضمن ما يُتوقَّف عنه لأن «Claude يقرأ المستودع بنفسه» ([Best practices](https://code.claude.com/docs/en/best-practices))، بينما صفحة الذاكرة ما زالت تذكر «معمارية المشروع» ضمن استخداماته، ومقال «Steering Claude Code» (18 حزيران 2026) يذكر «تخطيط المجلدات» ([Steering Claude Code](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)). الموقف الأشد يوافق دراسة من طرف ثالث (ETH زيورخ، arXiv 2602.11988) وجدت أن ملفات السياق لا تحسّن نجاح المهام عمومًا وترفع الكلفة بأكثر من 20% وأن النظرات العامة على المستودع غير مفيدة ([arXiv](https://arxiv.org/abs/2602.11988))؛ قُرئ ملخص الدراسة فقط، وهي قاست إصلاح مشكلات في مستودعات قائمة لا بناءً من الصفر. توصية الباحثين: خذ بالموقف الأشد، واترك المعمارية للشيفرة ولوثيقة `overview.md` التي تُقرأ عند الحاجة.

الهيكل التالي مسودة للباحثين وليس نصًا من Anthropic، والأوامر فيه أسماء مؤقتة حتى تُختار التقنية. هو بالإنجليزية لأن كل ما يُخزَّن في المستودع إنجليزي والنصوص العربية تُقتبس حيث تكون هي المحتوى (سبب هذا الاختيار في آخر القسم).

```markdown
# Mahalli
<!-- Maintainer notes go in HTML comments: they are stripped before loading. -->

## Commands
- Fast check: `scripts/verify fast`  (format, lint, types, unit tests of changed modules)
- Full check: `scripts/verify full`  (all tests, including migrations and sync)
- One test file: <fill in after the stack ADR>
- Run the app: `scripts/dev`

## Language
Docs, code, comments and commits are in English. Every user-visible string is Arabic (RTL),
quoted exactly from the spec or `GLOSSARY.md`. Reply to the owner in Arabic.

## Invariants the code cannot tell you
- Offline-first: the local database is the source of truth; UI code never calls the network.
- Money goes through the Money type only (integer minor units + currency code). No floats
  in money paths: rounding drift accumulates in the ledger.
- The exchange rate is frozen on each invoice line at sale time. Rate changes never rewrite history.
- Ledger and audit-log rows are insert-only. A correction is a reversing entry linked to the original.
- An issued invoice is never edited; it is reversed by a credit note.
- An IMEI is unique and is in exactly one state at a time.
- Every sync operation carries a client-generated id and is applied at most once.
- Released migrations are never edited; add a new one.
- Accepted ADRs and constraints are binding. If one blocks the task, stop and propose a superseding ADR.
- Acceptance checks of a `ready` spec are read-only while implementing. If one is wrong, stop and say so.

## Session protocol
Start: read `docs/progress/STATUS.md` and `git log -15`; run the fast check before new work.
End: show evidence for each acceptance check; update `features.json` (status fields only),
`STATUS.md` and `log.md`; commit on a branch.

## Doc map (read when ...)
- `docs/specs/S-NNN-*.md`: the slice being built.
- `GLOSSARY.md`: before naming anything or writing UI text.
- `docs/product/constraints.md`: before touching pricing, currency display, invoices or tax.
- `docs/product/open-questions.md`: when a spec cites a Q-NN.
- `docs/decisions/README.md`: before any technology or design choice.
- `docs/architecture/data-model.md`, `sync.md`: before touching the schema or sync.
```

صيانة الملف مبنية على محفّزات لا على مواعيد. أضف سطرًا حين يكرر Claude الخطأ نفسه مرة ثانية، أو تلتقط المراجعة شيئًا كان يجب أن يعرفه، أو تكتب في المحادثة التصحيح الذي كتبته في الجلسة السابقة ([Memory](https://code.claude.com/docs/en/memory)). ومقال نصائح المستخدم المتقدم يقول «حدّث CLAUDE.md بعد كل خطأ» ([Power user tips](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips)، كما نُقل)، وهذا يشدّ في اتجاه معاكس لحدّ الـ200 سطر. التوفيق استنتاج: الإضافة عند التكرار الثاني لا الأول، ونقل الإجراءات إلى مهارات، وتشذيب دوري بأمر `/doctor prompt-audit` المتاح منذ v2.1.283، وهو يبحث عن «تعليمات كُتبت لنماذج أقدم، وإشارات إلى ملفات أو أوامر غير موجودة، وملفات يناقض بعضها بعضًا» ([Memory](https://code.claude.com/docs/en/memory)). وللبدء: `/init` يولّد مسودة، و«العمل بعدها معظمه حذف أسطر» ([Best practices](https://code.claude.com/docs/en/best-practices)).

### القواعد والمهارات والوكلاء الفرعيون تُضاف حين يتكرر الطلب لا قبله

القاعدة في `.claude/rules/` ملف Markdown في رأسه حقل `paths` (وهو الحقل الوحيد الذي يُقرأ)، وتُحمَّل حين يقرأ Claude أو يكتب أو يعدّل ملفًا يطابق النمط؛ والقاعدة بلا `paths` تُحمَّل عند الإقلاع بأولوية CLAUDE.md نفسها. انتبه إلى أن القاعدة لا تعمل حين يُغيَّر الملف بأمر صدفة مثل `sed -i` ([Memory](https://code.claude.com/docs/en/memory)). لـ«محلّي» تكفي خمسة ملفات بعد وجود الشيفرة (استنتاج): `money.md` و `sync.md` و `i18n-rtl.md` و `migrations.md` و `tests.md`، كل منها موضوع واحد.

المهارة مجلد فيه `SKILL.md`، ولا يدخل السياق منها إلا الاسم والوصف حتى تُستدعى، ثم يبقى جسمها في السياق لبقية الجلسة. الوصف مع `when_to_use` يُقتطع عند 1,536 حرفًا، والجسم يُستحسن أن يبقى دون 500 سطر مع نقل المراجع إلى ملفات مجاورة. الإجراء ذو الأثر الجانبي (إصدار، ترحيل على بيانات حقيقية) يأخذ `disable-model-invocation: true` فلا يبدؤه إلا أنت بكتابة `/name` ([Skills](https://code.claude.com/docs/en/skills)، كما نُقل؛ [Best practices](https://code.claude.com/docs/en/best-practices)). متى تُنشأ؟ حين تكتب الطلب نفسه مرارًا، أو تلصق الدليل نفسه للمرة الثالثة ([Extend Claude Code](https://code.claude.com/docs/en/features-overview)). فابدأ بلا مهارات أو بواحدة، والمرشحات الأولى لـ«محلّي» (استنتاج): `start-session` و `write-spec` و `close-slice` و `new-migration` و `release`. و `.claude/commands/` ما زال يعمل لكنه الشكل القديم.

الوكيل الفرعي (subagent) ملف في `.claude/agents/` رأسه يحدد الاسم والوصف والأدوات والنموذج وجسمه موجِّه النظام. موقف Anthropic الحالي منه محدد: يفيد في تشغيل قطع مستقلة بالتوازي، وإبعاد المخرجات الطويلة عن المحادثة الرئيسية، والحصول على مراجِع لم يرَ كيف كُتبت الشيفرة، وتقييد الأدوات؛ لكنه «لا يعطي جوابًا أذكى»، ويكلّف رموزًا إضافية وأحيانًا وقتًا لأنه يجمع من جديد سياقًا كانت محادثتك تملكه ([Best practices](https://code.claude.com/docs/en/best-practices)). الوكيل الوحيد المبرَّر من اليوم الأول هو المراجِع للقراءة فقط، ومثاله الرسمي: أدواته `Read, Grep, Glob`، ونصه «أنت تراجع شيفرة لم تكتبها. قارن الملفات المتغيرة بالمواصفة المعطاة، تحقق أن كل متطلب منفَّذ وأن للحالات الطرفية المذكورة اختبارات، وبلّغ فقط عن الفجوات التي تمس الصحة. تجاوز الأسلوب». والقيد هنا تفرضه Claude Code لا يطلبه الموجِّه ([Best practices](https://code.claude.com/docs/en/best-practices)). تنبيه: `/rewind` لا يستعيد معظم تعديلات الوكلاء الفرعيين، فالرجوع عنها يكون بـ git ([Checkpointing](https://code.claude.com/docs/en/checkpointing)).

### الإعدادات والأذونات والـ hooks هي الطبقة التي لا تعتمد على حكم النموذج

ملف `.claude/settings.json` يُرفع إلى git، و `settings.local.json` شخصي، و `~/.claude/settings.json` لتفضيلاتك في كل المشاريع؛ والأسبقية من الأعلى: المُدار، ثم `--settings`، ثم المحلي، ثم المشروع، ثم المستخدم، والقوائم مثل `permissions.allow` تُدمج ولا تُستبدل. تطبيق سطح المكتب و CLI و VS Code تقرأ الملفات نفسها. ملف المشروع لا يستطيع ضبط `permissions.defaultMode` على `auto` ولا `bypassPermissions`، وإعداد `autoMode` يُتجاهَل فيه ([Settings](https://code.claude.com/docs/en/settings)). قواعد الأذونات تُقيَّم بالترتيب: deny ثم ask ثم allow، وقاعدة allow لا تستثني من deny، و**قواعد deny تصمد في كل وضع بما فيه auto و bypassPermissions** ([Permissions](https://code.claude.com/docs/en/permissions)؛ [Best practices](https://code.claude.com/docs/en/best-practices)). لكن لقواعد أوامر الصدفة حدّ صريح: قاعدة `Bash(...)` أو `PowerShell(...)` تطابق نص الأمر الذي يكتبه Claude، ولا تطابق البرنامج نفسه إن استُدعي بشكل آخر، فهي «ليست حدًّا أمنيًا» ([Permissions](https://code.claude.com/docs/en/permissions)). لذلك حماية ملف تكون بقاعدة مسار (`Read(...)` أو `Edit(...)`) وبإبقائه خارج مجلد المشروع، لا بنمط أمر.

الـ hooks هي الطبقة الحتمية، بشرط نوعها: hook من نوع `prompt` أو `agent` «يسأل نموذجًا آخر أن يقرر، فليس حتميًا»؛ للإلزام استخدم `command` أو `http` أو `mcp_tool`، وأضف `onFailure: "block"` على `PreToolUse` كي يوقف العطل أو انتهاء المهلة الإجراء أيضًا ([Best practices](https://code.claude.com/docs/en/best-practices)). رمز الخروج 2 يحجب: يمنع استدعاء الأداة في `PreToolUse`، ويمنع إنهاء الدور في `Stop` ويعيد ما كُتب على stderr إلى Claude سببًا. في `PostToolUse` الأداة نُفّذت فعلًا، فلا يصلح لمنع شيء ([Hooks](https://code.claude.com/docs/en/hooks)، كما نُقل). ورفض الـ hook يحجب الأداة حتى في وضع `bypassPermissions` ([Hooks guide](https://code.claude.com/docs/en/hooks-guide)). وثلاثة حدود موثّقة: التعديلات عبر أوامر الصدفة تتجاوز مطابِق `Edit|Write` (فأضف `Bash|PowerShell` أو افحص الشجرة في `Stop`)؛ و hook الإيقاف يُتجاوَز بعد ثماني حجبات متتالية بلا استدعاء أداة، ويجب أن يقرأ سكربته الحقل `stop_hook_active` ويخرج مبكرًا إن كان `true`؛ وهو يعمل بعد كل ردّ، فلا تضع فيه مجموعة الاختبارات الكاملة ([Hooks guide](https://code.claude.com/docs/en/hooks-guide)).

المجموعة المفروضة المقترحة لـ«محلّي» أربع بوابات فقط (استنتاج يلتزم بوصية «أبقِها صغيرة»): تنسيق بعد كل تعديل (`PostToolUse` على `Edit|Write`)؛ حماية مسارات (`PreToolUse` مع قواعد `Edit(...)` مطابقة) للترحيلات المنشورة ولقطات المخطط المصدَّرة وملفات golden واختبارات القبول و `.env*` ومفاتيح التوقيع؛ فحص سريع عند `Stop` (الأنواع و lint واختبارات وحدات الأقسام المتغيرة)؛ وحجب قائمة قصيرة من الأوامر المدمّرة على `Bash|PowerShell`. حماية الترحيلات يجب أن تسمح بإضافة ملف ترحيل جديد وتمنع تعديل الموجود في `git ls-files` فقط، وإلا حجبت عملًا مشروعًا. المثال التالي يجمع صيغ الأذونات الموثّقة مع مسودة hook للباحثين **لم تُجرَّب**:

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "permissions": {
    "deny": ["Read(./.env)", "Read(./.env.local)", "Read(./secrets/**)"],
    "ask": ["Bash(git push *)", "PowerShell(git push *)"],
    "allow": ["Bash(scripts/verify *)", "PowerShell(scripts/verify *)"]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe",
            "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File",
                     "${CLAUDE_PROJECT_DIR}/.claude/hooks/protect-paths.ps1"],
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

ملفات الإعداد JSON صارم بلا تعليقات ولا فواصل زائدة، و `/status` يبيّن أي المصادر حُمّل، و `/hooks` يعرض الـ hooks المضبوطة للقراءة فقط ([Settings](https://code.claude.com/docs/en/settings)؛ [Hooks guide](https://code.claude.com/docs/en/hooks-guide)).

### وثائق المنتج تحوّل النطاق المعتمد ولا تعيد تفسيره

Anthropic لا تفرض مجموعة وثائق بعينها، لكنها تصف بدقة نمطًا لحفظ الحالة عبر الجلسات جُرّب في بناء تطبيقات كاملة. جلسة أولى مختلفة تبني السقالة: قائمة ميزات منظَّمة كل بنودها «لم تنجح بعد»، وسكربت تشغيل، وملف تقدّم، و commit أول. ثم جلسات متكررة تبدأ كل منها بقراءة ملف التقدّم وسجل git وتشغيل اختبار أساسي قبل أي عمل جديد، وتنتهي بشيفرة صالحة للدمج و commit وصفي وتحديث للتقدّم ([Effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)، كما نُقل). واختار الفريق JSON لقائمة الميزات لأن النموذج أقل ميلًا إلى تعديل JSON أو الكتابة فوقه خطأً من Markdown، وسُمح لجلسات البناء بتغيير حقل النجاح وحده، مع عبارة صريحة: «من غير المقبول حذف الاختبارات أو تعديلها». ووثائق الموجّهات الحالية تعيد الوصفة: صيغ منظَّمة لبيانات الحالة، نص حر لملاحظات التقدّم، و git سجلًّا ونقاط استعادة ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)).

«محلّي» يملك أصلًا ما اضطرت جلسة Anthropic الأولى إلى اختراعه: نطاق معتمد من ثمانية عشر قسمًا و175 ميزة في ثلاث مراحل. فالجلسة صفر (استنتاج) تحوّل ذلك النطاق إلى `features.json` وملفات الأقسام و `constraints.md` و `open-questions.md` و `STATUS.md`، ولا توسّع النطاق ولا تعيد تفسيره. درجة السند لكل ميزة في تقرير النطاق (مصدر، استنتاج، ميداني) تصير حقلًا في البيانات لا يغيّره Claude، والدرجة «ميداني» سبب لتنفيذ نحيف قابل للعكس مربوط بسؤال Q. شكل المدخلة المقترح:

```jsonc
{
  "id": "F-INV-014",
  "module": "inventory",
  "title": "Receive stock by scanning IMEI",
  "phase": 1,
  "evidence": "source",            // source | inference | field  (never changed by the agent)
  "depends_on": ["F-INV-001"],
  "blocked_by": [],                // Q-.. ids that must be answered first
  "slice": "S-021",                // null until a slice spec claims it
  "status": "not_started",         // not_started | specified | in_progress | implemented | verified | deferred
  "verified": { "commit": null, "date": null, "evidence": null }
}
```

قواعد الكتابة المقترحة (استنتاج من قاعدة Anthropic «يغيّر حقل النجاح فقط»): في جلسة بناء يغيّر Claude الحقلين `status` و `verified` وحدهما؛ والحالة `verified` تتطلب أن تكون كل فحوص القبول شُغّلت في الجلسة نفسها ودليلها مسجَّل؛ وسكربت صغير يتحقق من مخطط الملف ضمن `scripts/verify`. ومع 175 مدخلة يُستحسن سكربت `scripts/next-slice` كي يستعلم Claude عن القائمة بدل قراءتها كاملة.

لكل حقيقة بيت واحد، لأن Anthropic تحذّر من أنه «إذا تناقضت تعليمتان فقد يختار Claude إحداهما اعتباطًا» ([Memory](https://code.claude.com/docs/en/memory)). قاعدة العمل في ملف قسمها، والمصطلح في المسرد، واختيار التقنية في ADR، والقيد السوري في `constraints.md`، والحالة في `features.json` و `STATUS.md`، والأمر في CLAUDE.md؛ والمواصفة تشير إلى معرّف القاعدة ولا تعيد نصها (استنتاج). ثلاثة سجلات تحتاج تفصيلًا:

**القرارات (ADR).** هي بالضبط «القرار الذي اتُّخذ في اجتماع» الذي تقول Anthropic إن Claude لا يراه ([Best practices](https://code.claude.com/docs/en/best-practices))، لكن Anthropic لا تحدد لها صيغة. الصيغة المقترحة من طرف ثالث: MADR 4.0.0 في `docs/decisions/NNNN-title.md` بأقسام السياق والخيارات والقرار، مع قسم «Confirmation» (الفحص الذي يثبت التزام الشيفرة) ([MADR](https://adr.github.io/madr/))، وقاعدة Nygard: صفحة أو صفحتان، ترقيم لا يُعاد استخدامه، والقرار المنقوض يبقى ويُوسم «superseded» ([Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)). ولا يوجد دليل تجريبي على أن ADR يمنع فعلًا إعادة فتح القرارات من قِبل وكلاء البرمجة؛ الحجة منطق ممارسين.

**الأسئلة المفتوحة.** لا إرشاد من Anthropic هنا، والصيغة تركيب للباحثين: كل سؤال Q يحمل «افتراض عمل» أقررته أنت و«حاجز تصميم» يُبقي تغيير الجواب رخيصًا، وحقل «حاجب: نعم أو لا». Claude يبني على الافتراض ويذكر رقم السؤال في المواصفة وفي تعليق عند نقطة العزل، ولا يغيّر حالة السؤال أبدًا. مثال من نطاق «محلّي»: نص تعميم 16 كانون الأول 2026 لم يُقرأ مباشرة؛ افتراض العمل أن البيع والعرض والفوترة بالليرة فقط؛ وحاجز التصميم أن «سياسة عملة العرض» إعداد لكل فرع لا شيفرة ثابتة. السؤال غير حاجب، فالبناء يمضي.

**المسرد.** Anthropic تقول «اختر مصطلحًا واحدًا واستخدمه في كل مكان» ([Skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices))، وتوصي بتقديم النص غير الإنجليزي بخطّه الأصلي لا منقحرًا ([Multilingual support](https://platform.claude.com/docs/en/build-with-claude/multilingual-support)). لكنها لا تنشر شيئًا عن مسارد ثنائية اللغة، ولم يُعثر على أي مصدر، منها أو من غيرها، عن مواءمة مصطلحات واجهة غير إنجليزية مع معرّفات إنجليزية في مشروع يبنيه وكيل. الصيغة التالية تركيب كامل للباحثين، مبني على ممارسة طرف ثالث لملف `GLOSSARY.md` في جذر المستودع ([aihero](https://www.aihero.dev/skills-domain-modeling)): المصطلح الإنجليزي هو مفتاح الربط بين المسرد والمواصفات والمعرّفات ومفاتيح الترجمة، والنص العربي في المسرد هو مصدر نص الواجهة، وكل كيان أو جدول أو قيمة تعداد جديدة تتطلب مدخلة في المسرد في الـ commit نفسه.

```markdown
## Installment sale
- Arabic UI term: بيع بالتقسيط
- Code identifier: `InstallmentSale` (entity), `installment_sales` (table), i18n prefix `sale.installment.*`
- Definition: A sale where the customer pays part now and the rest in scheduled installments.
- Not the same as: Deferred payment (آجل): one later payment, no schedule.
- Avoid: "credit sale", "taqseet" (transliteration)
- Rules live in: docs/product/modules/10-debts.md#installments
```

**لغة الوثائق.** التوصية (استنتاج بلا قاعدة من Anthropic): الوثائق الموجّهة إلى Claude والشيفرة والـ commits بالإنجليزية، وكل نص يراه المستخدم بالعربية ويُقتبس حرفيًا. الأسباب: المعرّفات والأدوات ووثائق التقنيات إنجليزية، فالوثيقة الإنجليزية تلغي خطوة ترجمة بين المواصفة والشيفرة؛ وخلط الاتجاهين في جداول Markdown وكتل الشيفرة يُتعب المراجعة البشرية؛ والفجوة المقيسة للعربية صغيرة في النماذج الكبيرة وأكبر في الصغير المستخدَم للوكلاء الرخيصين. على اختبار Global-MMLU تبلغ نتيجة العربية نسبةً إلى إنجليزية النموذج نفسه **99.2% لـ Opus 5.6 و99.6% لـ Fable 5.2 و98.7% لـ Sonnet 5.6 و96.6% لـ Haiku 5.5** ([Multilingual support](https://platform.claude.com/docs/en/build-with-claude/multilingual-support))؛ وهذا اختبار معرفة لا اختبار وكيل برمجة، ولا توجد مقارنة منشورة لأداء البرمجة بتعليمات عربية مقابل إنجليزية.

ملفا التقدّم يُقسَمان كي يبقى الملف الذي يُقرأ دائمًا صغيرًا (استنتاج). `STATUS.md` يُعاد كتابته كل جلسة:

```markdown
Milestone: M2 Sales core        Last verified slice: S-020 (commit abc1234)
Now: S-021 Receive stock by IMEI: in progress (AC-1..4 pass, AC-5..7 open)
Next: S-022, S-023 (see docs/roadmap/roadmap.md)
Known breakage: none            Blocked on owner: Q-07 (invoice numbering reset rule)
```

و `log.md` يُلحَق به فقط، من خمسة إلى عشرة أسطر لكل جلسة: ما أُنجز، بأي أمر تُحقِّق منه، ما جُرّب ورُفض ولماذا، القرارات، والتالي. تسجيل المحاولات الفاشلة ليس ترفًا: في تجربة Anthropic للحساب العلمي كان ملف التغييرات «دفتر مختبر» يسجّل المقاربات الفاشلة وأسبابها ([Long-running Claude](https://www.anthropic.com/research/long-running-claude)، كما نُقل). والذاكرة التلقائية (auto memory) ليست بديلًا: تُحفظ خارج المستودع في `~/.claude/projects/<project>/memory/` ولا تُرفع إلى git، فتصلح لتفضيلات عملك لا لحقيقة المشروع ([Memory](https://code.claude.com/docs/en/memory)).

## Opus 5.6 عند `medium` هو نقطة البدء، وتبديل النموذج آخر الروافع

Claude Opus 5.6 (المعرّف `claude-opus-5-6`) صدر في **21 كانون الأول 2026**، وحالته «نشط (الأحدث)»، ولن يُسحب قبل 21 كانون الأول 2027. تصفه Anthropic بأنه «مبني للبرمجة الوكيلية الطويلة ولعمل المعرفة، وهو النموذج الذي يُبدأ به لمعظم الأعمال». نافذة سياقه مليون رمز، وأقصى مخرجاته 128 ألف رمز، والتفكير التكيفي فيه يعمل دائمًا ولا يُطفأ، و effort الافتراضي `medium`، وحدّ معرفته تشرين الأول 2026، وسعره على API أربعة دولارات لمليون رمز إدخال وعشرون للإخراج، وقراءة الـ cache بـ 0.20 دولار ([Opus 5.6 overview](https://platform.claude.com/docs/en/models/opus-5-6/overview)). في Claude Code هو الافتراضي على خطط Pro و Max و Ultra و Team وحسابات API، والاسم المختصر `opus` يشير إليه ابتداءً من **Claude Code v2.1.354**، وهو الحد الأدنى المطلوب لاستخدامه ([Model configuration](https://code.claude.com/docs/en/model-config)، كما نُقل). يشترط احتفاظًا بالبيانات ثلاثين يومًا ما لم تكن المؤسسة مؤهلة لعدم الاحتفاظ ([Opus 5.6 overview](https://platform.claude.com/docs/en/models/opus-5-6/overview))؛ واستنتاج الباحثين أن الحساب الفردي لا يحتاج إجراءً هنا.

أرقام الإعلان كلها قياس Anthropic لنفسها، واستُخرجت بأداة جلب تلخّص (مرتين بالنتيجة نفسها) ولم يتحقق منها طرف مستقل: على FrontierCode 2.0 سجّل Opus 5.6 نسبة 57.6% مقابل 47.3% لـ Opus 5.5، وعلى Terminal-Bench 4.1 سجّل 73.0% مقابل 69.2%، ويصفه الإعلان بأنه «أكثر تدقيقًا من Opus 5.5، يقرأ المصادر بعمق ويبذل أكثر للتحقق من عمله» مع «تحسّن خاص في الرؤية والإدراك المكاني» ([الإعلان](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)). والإعلان نفسه يقرّ بأن الضوابط الأمنية «متحفظة حاليًا» وأن الحجب «سيشمل بعض العمل الذي يبدو غير ذي صلة». عمليًا: حين يُحجب طلب في Claude Code يُعاد تشغيله على نموذج احتياطي و«تستمر الجلسة على النموذج الاحتياطي»، والرجوع يكون بأمر `/model` ([Model configuration](https://code.claude.com/docs/en/model-config)). أحد المصنّفات يخص التشفير، وفي «محلّي» تشفير رمز القفل ورموز تفعيل تُتحقق دون اتصال؛ لا دليل على أن هذا العمل يُحجب، ووثيقة الموجّهات تقول إن المصنّفات «لا ينبغي أن تمس البرمجة الوكيلية» ([Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6))، لكن إن ظهر إشعار التحويل فتذكّر `/model`.

### سلوكه الموثّق: يختصر، ويطبّق قواعد الأسلوب حرفيًا، ويتحفظ أكثر مما تحتاج أحيانًا

أهم جملة في وثيقة موجّهات Opus 5.6 لمن يعمل عبر Claude Code هي: «الأنماط في هذه الصفحة للتطبيقات التي تستدعي API مباشرة. Claude Code يبني طلباته وموجّهاته بنفسه، فلا تحتاج إلى إضافة موجّهات هذه الصفحة إليه»، والقاعدة العامة: «أبقِ الموجّهات التي تعمل على Opus 5.5، وغيّرها فقط حيث ترى سلوكًا يصفه هذا الدليل» ([Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)). فالتحولات التالية تُعرَف لتُلاحَظ، لا لتُكتب لها أسطر مسبقة في CLAUDE.md.

في البرمجة الوكيلية «قد يبدأ باستدعاء الأدوات قبل أن يخبر المستخدم بخطته». وفي المهام الوكيلية «قد يكون أحذر مما تحتاج»: يتوقف عند أثر جانبي بسيط، أو يعامل تحذير وكيل آخر كقاعدة ويترك العمل ناقصًا. و«قد يقضي وقتًا طويلًا في تشغيل الاختبارات والبناء والسكربتات». ويكتب «بإيجاز أكثر من Opus 5.5»، وفي حالات نادرة بإيجاز مفرط. وفي العمل البصري «يُبقي عمله بسيطًا ما لم تطلب أكثر»؛ وإضافة جملة «Make visuals look better.» إلى رسالة المستخدم حسّنت معظم المخرجات البصرية في اختبار Anthropic بزيادة 15 إلى 40% في رموز الإخراج. وتقديراته للوقت تفترض أنه هو من سينفّذ العمل ([Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)). كل هذه الأرقام قيست على مهام API لا داخل Claude Code.

التحول الأهم لملفات التعليمات هو الحرفية. بحسب مرجع الترحيل المضمَّن مع Claude Code 2.1.354 (ملف `shared/model-migration.md` من مهارة `claude-api`، وليس له رابط عام)، Opus 5.6 يتبع قاعدة مثل «ضحِّ بالنحو من أجل الإيجاز» حرفيًا حيث كان Opus 5.5 لا يفعل غالبًا، فتصير كتابته أصعب قراءة. ووثيقة الموجّهات العلنية تقول الشيء نفسه: إن صعبت متابعة كتابته «فاحذف قواعد الأسلوب القديمة من موجِّه النظام، مثل القواعد التي تطلب إسقاط النحو للإيجاز» ([Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)). ومما ورثه عن Opus 5 بحسب المرجع نفسه: يتحقق من عمله دون أن يُطلب منه، فتعليمات التحقق العامة تسبّب تحققًا زائدًا، وهذا مؤكد علنًا لـ Opus 5 ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices))؛ ويفوّض إلى الوكلاء الفرعيين بسهولة أكبر، فتُزال أي تعليمات «فوِّض أكثر» كُتبت لنماذج أقدم. ولم يُعثر على أي قول خاص بـ Opus 5.6 عن ميله إلى الإفراط في الهندسة أو التقصير فيها، ولا عن سلوكه في كتابة الاختبارات؛ فقاعدة نطاق في CLAUDE.md تُضاف فقط إن ظهر السلوك.

### مستوى effort هو مفتاح عمق التفكير، ويُضبط في أول الجلسة

المستويات خمسة: `low` و `medium` و `high` و `xhigh` و `max`. توصية Anthropic لـ Opus 5.6: «ابدأ بـ `medium`، الافتراضي... استخدم `low` حيث تصمد الجودة، واستخدم مستوى أعلى حيث يستحق كسب الجودة كلفته»، مع تنبيه أن المستوى «لا ينتج مقدار التفكير نفسه كما في Opus 5.5» ([Effort](https://platform.claude.com/docs/en/build-with-claude/effort)). ودليل Claude Code لاختيار المستوى: `low` للتبادل السريع الذي تراجع كل نتيجة فيه (عصف ذهني، مسودة أولى، إعادة تسمية)؛ `medium` للعمل الهندسي اليومي بنطاق واضح كتنفيذ ميزة جديدة؛ `high` للعمل الذي يهم فيه التحقق أو تُحتمل فيه الحالات الطرفية كإصلاح خطأ في شيفرة قائمة؛ `xhigh` لتفكير أعمق بإنفاق أعلى؛ `max` للمشكلات الصعبة التي تريد أن يعمل عليها Claude دونك، و«قد يُظهر عوائد متناقصة ويميل إلى الإفراط في التفكير» ([Model configuration](https://code.claude.com/docs/en/model-config)، كما نُقل).

هنا تباين داخل مواد Anthropic يُحسم بالتجربة. صفحة أفضل الممارسات تقول إن `medium` «يكفي تمامًا لعمل الميزات اليومي بنطاق واضح» وإن الرفع إلى `high` أو `xhigh` يكون حين تعتمد الصحة على حالات يسهل إغفالها (خطأ في شيفرة غير مألوفة، اختبار متقلب، تغيير مخطط له قرّاء كثر)، وأن `max` على المهام العادية «يميل إلى الإفراط في التفكير» ([Best practices](https://code.claude.com/docs/en/best-practices)). ومقال نصائح المستخدم المتقدم يقول إن فريق Claude Code يستخدم `xhigh` للبرمجة المعقدة و `max` لتصحيح الأخطاء الصعب والمعمارية ([Power user tips](https://support.claude.com/en/articles/14554000-claude-code-power-user-tips)، كما نُقل). ولا توجد أرقام منشورة لكلفة كل مستوى على Opus 5.6؛ أقرب قياس هو لـ Opus 5.5 على اختبار داخلي للبرمجة الوكيلية: 74.8% عند `low` بـ 0.35 دولار للمحاولة، و86.6% عند `medium` بـ 0.84، و88.4% عند `high` بـ 1.38، و91.1% عند `xhigh` بـ 4.11 ([Optimizing for cost and intelligence](https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence)). أي أن القفزة الكبيرة على ذلك الجيل كانت من `low` إلى `medium`، وأن `xhigh` كلّف ثلاثة أضعاف `high` مقابل أقل من ثلاث نقاط.

طرق الضبط في Claude Code: الأمر `/effort` أو منتقي النموذج، والمفتاح `effortLevel` في إعدادات المشروع أو المحلية (يقبل من `low` إلى `xhigh`، ويُتجاهَل في ملف إعدادات المستخدم لهذه النماذج)، والحقل `effort:` في رأس مهارة أو وكيل فرعي، والكلمة `ultrathink` في الطلب لرفع دور واحد دون تغيير الجلسة. عبارات «think» و«think hard» و«think more» تُمرَّر نصًا عاديًا ولا تُعامَل ككلمات مفتاحية ([Model configuration](https://code.claude.com/docs/en/model-config)، كما نُقل). ولأن `model` و `effortLevel` يُقرآن عند بدء الجلسة، ولأن تبديل النموذج أو effort في منتصفها قد يُفقدك الـ cache، فالتوصية «اضبط النموذج و effort في البداية» ([Maximizing the value of your sessions](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions)، كما نُقل).

### جدول اختيار النموذج و effort بحسب نوع المهمة

Anthropic تنشر السلّم العام فقط: «ابدأ بـ Opus لمعظم البرمجة والعمل المعقد متعدد الخطوات، وانتقل إلى Sonnet، وهو أقل كلفة، للمهام الأخف المحددة النطاق»، و«للوكلاء الفرعيين البسطاء حدّد `model: haiku`» ([Manage costs](https://code.claude.com/docs/en/costs))، و«ضبط effort يعمل غالبًا أفضل من تبديل النموذج»، و Fable 5.2 حين «تقصّر تقييماتك على Opus 5.6 عند effort أعلى» ([Choosing the right model](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model)). الجدول التفصيلي التالي استنتاج الباحثين مركَّب من تلك الأقوال على مهام «محلّي»، وليس جدولًا تنشره Anthropic.

| نوع المهمة في «محلّي» | النموذج و effort | أساس التوصية |
|---|---|---|
| ميزة يومية بنطاق واضح: شاشة، نموذج إدخال، تقرير | Opus 5.6 عند `medium` | Opus لمعظم البرمجة؛ `medium` للعمل الهندسي المحدد |
| منطق المال والعملتين، دفتر الديون، حالات IMEI، المزامنة وحل التعارض، الترحيلات، خطأ في شيفرة قائمة | Opus 5.6 عند `high` | `high` حيث يهم التحقق وتُحتمل الحالات الطرفية |
| قرار معماري أو خطة تغيير كبير: قرارات التقنية، بروتوكول المزامنة | Opus 5.6 في plan mode عند `high`، أو `ultrathink` لدور واحد | الرفع حين تعتمد الصحة على ما يسهل إغفاله |
| خطأ عنيد يصعب إعادة إنتاجه، أو تشغيل طويل تتركه وحده | Opus 5.6 عند `xhigh`؛ و `max` لجلسة واحدة غير مراقَبة | وصف `xhigh` و `max` في الوثائق |
| ما بقي Opus 5.6 يقصّر فيه بعد `xhigh` | Fable 5.2 عند `high` مضبوطًا يدويًا | توصية Anthropic بالانتقال عند القصور فقط |
| شاشات عربية RTL، إيصالات، ملصقات | Opus 5.6 عند `medium` مع طلب صريح للحالات كلها وتسمية الأنماط البصرية غير المرغوبة | تحسّن الرؤية في الإعلان؛ «يُبقي عمله بسيطًا ما لم تطلب» |
| تعديل آلي واسع محدد: إعادة تسمية، نقل نصوص إلى ملفات الترجمة | Sonnet 5.6 عند `medium`، أو `/batch` | Sonnet للمهام الأخف المحددة |
| استكشاف الشيفرة، بحث، هضم مخرجات اختبارات وسجلات | وكيل فرعي على Haiku 5.5 (`model: haiku`) للقراءة فقط | «مهام الوكلاء الفرعيين» في مصفوفة الاختيار |
| مراجعة تغيير | `/code-review` على Opus 5.6 بسياق جديد؛ `high` للتغييرات الحساسة؛ `ultra` قبل دمج كبير عالي الخطر | صفحات المراجعة |
| تعديل صغير، سؤال سريع، عصف ذهني | النموذج الحالي عند `low` | وصف `low` |

ملاحظات على الجدول. Haiku 5.5 عند `low` و `medium` «يبلّغ أحيانًا عن تغيير شيفرة بأنه تم دون تشغيل فحص» بحسب المرجع المضمَّن، فاحصره في القراءة أو أعطه أمر تحقق صريحًا. و Sonnet 5.6 «يتبع تعليمات التنسيق عن قرب شديد» ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices))، وبحسب المرجع المضمَّن «يُغفل أحيانًا تفاصيل مهمة» في تقريره النهائي، فراجع على هذا الأساس أي ملف وكيل يثبّت `model: sonnet`. والاسم المختصر `opusplan` يستخدم Opus في plan mode ثم Sonnet للتنفيذ ([Model configuration](https://code.claude.com/docs/en/model-config))، وهو خيار كلفة لا خيار جودة. والوكلاء المبنيّون Explore و Plan و general-purpose يعملون افتراضيًا على نموذج الجلسة، أي Opus 5.6، ولتشغيل الاستكشاف بكلفة أقل يُعرَّف وكيل باسم `Explore` فيه `model: haiku` ([Subagents](https://code.claude.com/docs/en/sub-agents)، كما نُقل).

**تعارض غير محسوم: Opus 5.6 مقابل Fable 5.2.** الوثائق تسمّي Fable 5.2 «أعلى قدرة متاحة» وتسعّره بضعف Opus 5.6 (8 و40 دولارًا لمليون رمز) ([Models overview](https://platform.claude.com/docs/en/models/overview))، لكن جدول الإعلان كما استُخرج يُظهر Opus 5.6 متقدمًا على Fable 5.2 في كل اختبار، ومنها اختبارا البرمجة الوكيلية (FrontierCode 2.0: 57.6% مقابل 50.2% وكلاهما عند `xhigh`) ([الإعلان](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)). المصادر لا توفّق بين القولين، والإعلان لا يقول متى يُفضَّل Fable. فأيهما أقوى على شيفرة «محلّي» مسألة تُجرَّب ولا تُفترض. وثلاث حقائق تجعل Fable استثناءً لا عادة: ليس افتراضيًا على أي خطة وقد يُحاسَب من رصيد الاستخدام؛ و effort الافتراضي له في Claude Code هو `medium` بينما توصية Anthropic على API هي `high`، فيُرفع يدويًا ([Effort](https://platform.claude.com/docs/en/build-with-claude/effort)؛ [Model configuration](https://code.claude.com/docs/en/model-config))؛ وبحسب دليله «يميل إلى الإضافة فوق البنية القائمة» ولو كرّر شيفرة موجودة ما لم يُقل له إنه مالك الشيفرة، وعبارة الملكية نفسها جعلته يجري تغييرات لم يطلبها أحد ([Prompting Claude Fable 5.2](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2)).

**fast mode غير متاح لـ Opus 5.6.** على API وخطط الاشتراك «ليس متاحًا عمومًا لـ Opus 5.6»، وتفعيل `/fast` يبدأ الجلسات الجديدة على Opus 5.5 بسعر الوضع السريع ويُحاسَب من رصيد الاستخدام حتى مع بقاء حصة في الخطة؛ وإن اخترت Opus 5.6 عمل بالسرعة العادية ولو أظهر `/fast` أنه مفعَّل ([Fast mode](https://code.claude.com/docs/en/fast-mode)). الإعلان يقول إنه «قادم قريبًا» دون تاريخ. التوصية: أبقِ الوضع السريع مطفأً، وللسرعة اخفض effort.

**الكلفة على الاشتراك.** حدود الجلسة والأسبوع مشتركة بين كل النماذج، فتبديل النموذج لا يعيد الوصول بعدها؛ أما رسالة «بلغت حدّ Opus» فيُتجاوز أثرها بالانتقال إلى نموذج من عائلة أخرى. والأمر `/usage` يعرض ما يُحتسب على حدودك مع توصيات قابلة للتطبيق، مثل تقليص CLAUDE.md أو خفض effort ([Manage costs](https://code.claude.com/docs/en/costs)). ولم يُعثر على أرقام منشورة لمقدار استخدام Opus 5.6 الذي تتضمنه كل خطة. سبب غلاء الجلسات الطويلة موثّق: Claude Code يرسل المحادثة كاملة مع كل طلب، و`/clear` «لا يكلّف شيئًا» بينما `/compact` نفسه طلب كبير ([Manage costs](https://code.claude.com/docs/en/costs)).

## اكتب الطلب لزميل جديد: هدف، ونطاق، وفحص، ودليل

القاعدة الأولى في الوثائق: «إن سمّيت الملف ووصفت العَرَض وقلت كيف يبدو الإصلاح من البداية، وفّرت على نفسك جولة تصحيحات». مثالاها: «fix the login bug» يصير «users report login fails after the session times out. look at token refresh in src/auth/, write a failing test that reproduces it, then fix it»؛ و«add a calendar widget» يصير «follow the pattern in HotDogWidget.php and build a calendar widget that lets you pick a month and page between years. no new libraries». وسلّم الشيء نفسه بدل وصفه: ملف بـ `@`، لقطة شاشة ملصقة، مخرجات أمر ([Best practices](https://code.claude.com/docs/en/best-practices)).

القاعدة الثانية تخص النطاق، وهي الأهم لتطبيق أعمال فيه مئات الشاشات: «Claude يميل إلى قراءة الطلب قراءة متحفظة وبناء أصغر شيء يحققه»، فحين تريد النسخة الكاملة قلها: «be ambitious: empty and error states, the save flow wired up, keyboard navigation, not just the layout». وتوضح الصفحة أن هذا إخبار عن النطاق «الذي تعرفه أنت وحدك» وليس عن مقدار التفكير ([Best practices](https://code.claude.com/docs/en/best-practices)). ووثائق المنصة توافق: «إن أردت أن يفعل Claude أكثر مما تتطلبه المهمة حرفيًا فاطلبه صراحة» ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)). استنتاج: كل طلب شاشة في «محلّي» يذكر حالات الفراغ والتحميل والخطأ وانقطاع الإنترنت وتخطيط RTL، وإلا فتوقّع تخطيطًا فقط.

القاعدة الثالثة: اشرح السبب واترك الطريقة. «فكّر في Claude كموظف جديد لامع ينقصه السياق»؛ واختبار الزميل: لو أربك الطلب زميلًا لا يعرف المهمة فسيربك Claude. «لا تستخدم علامات الحذف أبدًا» أضعف من شرح أن الردّ سيُقرأ بمحرك نطق لا يعرف كيف يلفظها، لأن Claude «يعمّم من التفسير». و«فضّل التعليمات العامة على الخطوات الإلزامية»، فالخطوات المرقّمة فقط حين يهم الترتيب أو الاكتمال، وقل ما يُفعل لا ما لا يُفعل. وفرّق بين الفعل والاقتراح: «هل تقترح تغييرات؟» تعطي اقتراحات، و«غيّر هذه الدالة» تعطي تعديلًا ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)).

القاعدة الرابعة: ضع الفحص في الطلب واطلب الدليل. «أعطِ أهداف تحقق: ضمّن حالات اختبار، ألصق لقطات، أو عرّف المخرَج المتوقع» ([Manage costs](https://code.claude.com/docs/en/costs))، ثم اطلب «الأمر الذي شغّله ومخرجاته، أو اللقطة»، لأن عبارة «كل الاختبارات تنجح» وحدها «تخبرك بالقليل» ([Best practices](https://code.claude.com/docs/en/best-practices)). ولمنع تفصيل الحل على الاختبارات تنشر Anthropic صيغة جاهزة: «نفّذ حلًّا يعمل صحيحًا لكل المدخلات الصالحة لا لحالات الاختبار فقط... الاختبارات موجودة للتحقق من الصحة لا لتعريف الحل... وإن كانت المهمة غير معقولة أو كان أي اختبار خاطئًا فأخبرني بدل الالتفاف عليه» ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)).

من هذه القواعد يخرج هيكل من خمسة أجزاء لأي طلب مهمة (استنتاج): الهدف وسببه؛ أين ينظر أو أي نمط قائم يتبع؛ القيود؛ الفحص الذي يجب أن ينجح والدليل المطلوب؛ واتساع النطاق («كن طموحًا…» أو «هذا الإصلاح فقط»). والطلب الغامض مقبول للاستكشاف («ما الذي تحسّنه في هذا الملف؟»)، مع توقّع تصحيحات أكثر ([Best practices](https://code.claude.com/docs/en/best-practices)).

**عن لغة الطلب.** لا يوجد إرشاد من Anthropic خاص بكتابة الطلبات بالعربية ولا بعمل واجهات RTL. المتاح توصية عامة بأن «تصرّح بلغة الإدخال والإخراج» وأن تقدّم النص بخطّه الأصلي ([Multilingual support](https://platform.claude.com/docs/en/build-with-claude/multilingual-support)). القوالب التالية عربية كما ستكتبها أنت، والمسارات والمعرّفات فيها لاتينية كما هي في المستودع. وهي من صياغة الباحثين على القواعد أعلاه، فعدّلها حين ترى سلوكًا لا يناسبك.

**قالب 1: بدء الجلسة.** (صار في المستودع مهارة: يكفي أن تكتب `/start-session`.)

```text
اقرأ docs/progress/STATUS.md وآخر 15 commit، وشغّل `node scripts/verify.mjs` قبل أي عمل جديد.
ثم أخبرني في ثلاثة أسطر: أين وصلنا، هل البناء سليم، وما الشريحة التالية.
```

**قالب 2: مقابلة تنتهي بمواصفة.** (في جلسة مستقلة؛ البناء في جلسة جديدة بعدها. صار في المستودع مهارة: `/write-spec` متبوعة باسم الشريحة.)

```text
أريد تحديد الشريحة التالية: <اسم الشريحة ومعرّفات ميزاتها F-...>.
اقرأ docs/product/modules/<NN>-<module>.md و docs/product/constraints.md و GLOSSARY.md.
قابلني بأسئلة اختيار من متعدد عمّا لم يُحسم: النطاق وما هو خارجه، قواعد المال والتقريب،
الصلاحيات، ما يحدث دون إنترنت وعند تعارض المزامنة. استمر حتى تستطيع كتابة المواصفة.
ثم اكتبها في docs/specs/S-<NNN>-<name>.md وفق docs/specs/_template.md: نصوص الواجهة
بالعربية حرفيًا، وفحوص قبول مرقّمة بصيغة Given/When/Then يقابل كلًّا منها اختبار يمكن تشغيله.
لا تكتب شيفرة في هذه الجلسة. ما بقي غامضًا ضعه بعلامة [NEEDS CLARIFICATION].
```

**قالب 3: بدء ميزة من مواصفة.**

```text
ابنِ الشريحة الموصوفة في @docs/specs/S-<NNN>-<name>.md.
اتبع نمط <ملف أو شاشة قائمة>، ولا تضف مكتبة جديدة قبل أن تسألني.
ابدأ باختبارات القبول في commit مستقل وتأكد أنها تفشل، ثم نفّذ حتى ينجح `node scripts/verify.mjs`.
بعد ذلك لا تعدّل اختبارات القبول؛ إن بدا لك أن أحدها خاطئ فتوقف وأخبرني.
كن طموحًا في النطاق: حالات الفراغ والتحميل والخطأ وانقطاع الإنترنت، تخطيط RTL، وحفظ يعمل فعلًا،
لا التخطيط فقط.
عند الانتهاء أرني الدليل: الأمر الذي شغّلته وآخر مخرجاته، لقطة للشاشة بالعربية، وما لم تستطع التحقق منه.
```

**قالب 4: إصلاح خطأ.**

```text
العَرَض: <ما يحدث، ومتى، وعلى أي عميل>. المتوقع: <ما يجب أن يحدث>.
<لقطة الشاشة أو نص الخطأ أو مخرجات الأمر>
ابحث في <المسار أو القسم المرجّح>. اكتب أولًا اختبارًا يفشل ويعيد إنتاج الخطأ، ثم أصلح السبب لا العَرَض.
الإصلاح فقط: لا إعادة هيكلة ولا تحسينات مجاورة. ما تلاحظه خارج الخطأ اذكره في قائمة آخر تقريرك.
شغّل `node scripts/verify.mjs` وأرني مخرجاته، واشرح السبب الجذري في جملتين.
```

**قالب 5: طلب خطة.** (في plan mode، ولما تريد مراجعته قبل التنفيذ.)

```text
لا تعدّل أي ملف الآن. أريد خطة لـ<التغيير>.
اقرأ أولًا <المواصفة أو ADR أو الملفات ذات الصلة>، ولا تفترض شيئًا عن شيفرة لم تفتحها.
أريد في الخطة: الملفات التي ستتغير، ترتيب الخطوات، الأثر على المخطط والترحيلات والمزامنة،
كيف نتحقق من كل خطوة، المخاطر، وما يحتاج قرارًا مني.
إن وُجدت مقاربتان معقولتان فاعرضهما مع توصيتك وسببها. أفضّل <الأبسط / الأقل تغييرًا في المخطط>.
```

**قالب 6: طلب مراجعة.** (أو مباشرة `/code-review high`.)

```text
استخدم الوكيل الفرعي spec-reviewer بسياق جديد لمراجعة تغييرات هذا الفرع مقابل
@docs/specs/S-<NNN>-<name>.md.
تحقق أن كل متطلب وكل فحص قبول منفَّذ، وأن للحالات الطرفية المذكورة اختبارات فيها تأكيدات حقيقية،
وأن لا اختبار حُذف أو عُطّل أو أُضعف.
بلّغ عن كل فجوة تمس الصحة مع درجة خطورتها ودرجة ثقتك وموضعها (file:line). تجاوز الأسلوب والتنسيق.
لا تُصلح شيئًا؛ أعطني القائمة لأقرر.
```

**قالب 7: إنهاء الجلسة.** (الترتيب مهم هنا، فالخطوات مرقّمة. لإغلاق شريحة كاملة صار في المستودع مهارة: `/close-slice`.)

```text
ننهي الجلسة:
1) شغّل `node scripts/verify.mjs` مرة واحدة وأرني آخر مخرجاته.
2) حدّث docs/progress/feature-status.json (الحقول status و slice و verified فقط) و docs/progress/STATUS.md،
   وأضف مدخلة إلى docs/progress/log.md: ما أُنجز، بأي أمر تُحقِّق منه، ما جُرّب ورُفض ولماذا، والتالي.
3) إن صحّحت لك الشيء نفسه مرتين في هذه الجلسة فاقترح سطرًا واحدًا لـ CLAUDE.md أو لقاعدة في
   .claude/rules/ ولا تضفه قبل موافقتي.
4) اعمل commit على الفرع الحالي برسالة وصفية، وادفعه وافتح pull request. لا تدمج.
5) اذكر كل تغيير أجريته، وما فشل، وما افترضته، وما لم تقرأه أو تختبره.
```

في قالب المراجعة تفصيل مقصود. صفحة أفضل الممارسات توصي بإبقاء «تجاوز الأسلوب» لأن «المراجِع الذي يُطلب منه إيجاد مشكلات سيجد دائمًا شيئًا» ([Best practices](https://code.claude.com/docs/en/best-practices))، والمرجع المضمَّن يحذّر من أن عبارات مثل «بلّغ عن عالي الخطورة فقط» أو «كن متحفظًا» تُتبع حرفيًا فتُسقط ملاحظات صحيحة، ويوصي بطلب كل شيء مع الثقة والخطورة ثم الترشيح في خطوة منفصلة. التوفيق (استنتاج): حدِّد المراجعة بالفئة (الصحة لا الأسلوب) لا بعتبة الخطورة.

## من المواصفة إلى الدمج: شريحة عمودية واحدة، ومواصفة هي معيار المراجعة

سير العمل الذي تنصّ عليه Anthropic اليوم قصير: مقابلة («Interview me until you could write the spec, then write it to SPEC.md»)، ثم «ابدأ جلسة جديدة للبناء منها، فيبدأ البناء بسياق نظيف وتعريف مكتوب للإنجاز»، والملف نفسه هو ما يُوجَّه إليه المراجِع لاحقًا ([Best practices](https://code.claude.com/docs/en/best-practices)). ومقال «الطريق إلى دورة تطوير أصلها الذكاء الاصطناعي» (17 كانون الأول 2026) يضيف أن Claude يشغّل `/code-review` و `/verify` قبل الـ pull request، وأن الدمج إلى الفرع الرئيسي والنشر يبقيان بيد البشر ([AI-native SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start)، كما نُقل). ما يلي يملأ هذا الهيكل لحالة «محلّي».

### قبل أول ميزة: قرارات التقنية، ثم هيكل يمشي من الهاتف إلى الخادم

التقنية لم تُختر، فلا تُكتب معمارية مفصّلة قبل اختيارها. مخطِّط Anthropic في تجاربها يتعمد البقاء عند سياق المنتج والتصميم العام، لأن التفاصيل التقنية الخاطئة في المواصفة «تتسلسل أخطاؤها إلى التنفيذ» ([Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)، كما نُقل). الترتيب المقترح أربع محطات (استنتاج):

| المحطة | ما يُنتَج | لماذا هنا |
|---|---|---|
| M0a: جلسات قرار | ADR لكل من: إطار العميلين Android و Windows، المخزن المحلي، مقاربة المزامنة، الخادم، نوع المال ونوع المعرّفات، مقاربة الترجمة و RTL، أدوات الاختبار والتحقق | لا شيفرة منتج تبقى إلا بقرار. **قابلية أن يشغّل Claude التطبيق ويراه على كل منصة معيار صريح في القرار** |
| M0b: الهيكل الماشي | كيان واحد بسيط يُنشأ على عميل Android في شاشة عربية RTL، يُحفظ محليًا دون إنترنت، يُزامَن إلى الخادم، يظهر على عميل Windows، خلف تسجيل دخول، وفيه مبلغ واحد بنوع المال المختار، وعليه فحص آلي من طرف إلى طرف | يُجبر الهوية والمزامنة والمصادقة و RTL والمال على الوجود معًا في أنحف صورة |
| M0c: العُدّة | `scripts/verify`، تخطيط اختبارات القبول، CI، الـ hooks التي تحمي الاختبارات و `features.json` | كل ممارسات الاستقلالية تفترض فحص نجاح أو فشل |
| M1 وما بعدها | شرائح المرحلة الأولى بترتيب الاعتماديات | كل أساس يُوسَّع بأول شريحة تحتاجه |

مفهوم «الشريحة العمودية» ليس من Anthropic. مصدره ممارسون من طرف ثالث يصفون ميل الوكلاء إلى «توليد أفقي بسرعة الآلة» يترك آلاف الأسطر التي لم تعمل معًا قط، ويوصون بأنحف قطعة تمسّ كل طبقات المعمارية ([Dan Vega](https://www.danvega.dev/blog/stop-letting-ai-build-horizontally)). ما تقوله Anthropic يدعمه من جهة أخرى: ميزاتها في التجارب صيغت سلوكًا يراه المستخدم واختُبرت «كما يختبرها مستخدم بشري»، وهذا التوجيه «حسّن الأداء كثيرًا» بعد أن كان Claude يعلن اكتمال الميزة بعد اختبارات وحدات أو `curl` ([Effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)، كما نُقل). والاستثناء من «النحيف أولًا» هو الثوابت العابرة التي يغلو تعديلها لاحقًا ولا تظهر في ميزة واحدة: توليد المعرّفات للمزامنة دون اتصال، تمثيل المال والتقريب، سياسة الوقت والمنطقة الزمنية، حقول التدقيق، وإخراج النصوص و RTL. هذه تُحسم بـ ADR وتُفرض بقاعدة مسار واختبار قبل أن تتكاثر الشرائح (استنتاج، يسنده وصف Anthropic لحالة «الجسر الضيق» التي تحتاج تعليمات دقيقة، ومثالها ترحيلات قواعد البيانات، في [Skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)).

### وحدة العمل شريحة لها مواصفة، لا ميزة من القائمة ولا مشروع كامل

الميزات الـ175 تُجمَع في عدد أقل من الشرائح، كل شريحة قدرة واحدة يراها المستخدم، بفرع واحد و pull request واحد، يمكن مراجعتها مقابل مواصفتها في مرور واحد. ولا رقم من Anthropic لحجم المواصفة أو لما «يسع جلسة»؛ النطاق المقترح من 5 إلى 25 فحص قبول استنتاج من دورة في تجربة Anthropic بلغت معايير قبولها 27 ([Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)). وتوجيه 2025 «ميزة واحدة لكل جلسة» خفّ في 2026 بإسقاط تقسيم الدورات مع Opus 4.6، فالتقسيم اليوم مبرَّر بقابلية التحقق والمراجعة لا بضيق السياق.

حقول قالب المواصفة مأخوذة من قوالب طرف ثالث (Spec Kit من GitHub و Kiro من AWS)، دون أدواتهما. Spec Kit يولّد سبعة ملفات أو أكثر لكل ميزة، ومراجعة مستقلة (Birgitta Böckeler على martinfowler.com، تشرين الأول 2025) وجدت ملفاته «متكررة» و«مملة للمراجعة» وأن الوكيل بقي يتجاهل الملاحظات، وشبّهت Kiro على خطأ صغير بـ«مطرقة ثقيلة لكسر جوزة» ([Böckeler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)). فالقاعدة: خذ القوالب واترك الطقوس. القالب في ملف واحد:

```markdown
# S-NNN <Slice name>
Status: draft | ready | in-progress | verified | superseded    Phase: 1|2|3
Delivers features: F-...    Depends on: S-..., ADR-..., C-...    Open questions: Q-..

## Goal                 <!-- who gets what, and why: 2-3 sentences -->
## In scope / Out of scope
## Business rules       <!-- numbered BR-1..; money, rounding, permissions; reference module rules by id -->
## Data                 <!-- entities and fields in glossary terms -->
## UI and states        <!-- Arabic strings verbatim; RTL notes; empty, loading, error, offline states -->
## Edge cases           <!-- offline, sync conflict, duplicate IMEI, partial payment, permission denied -->
## Acceptance checks    <!-- AC-1..; Given/When/Then; each maps to a runnable test -->
## Assumptions and clarifications   <!-- no [NEEDS CLARIFICATION] may remain when Status = ready -->
## Definition of done   <!-- all AC pass with evidence; catalogue and STATUS updated; committed -->
## As-built notes       <!-- filled at close: deviations, follow-ups, rules promoted to module files -->
```

متى تلزم المواصفة؟ (استنتاج) لكل ما يسلّم ميزات من القائمة أو يغيّر قواعد العمل أو نموذج البيانات أو المزامنة. إصلاح الخطأ وتصحيح الواجهة الصغير يذهبان مباشرة إلى طلب معه اختبار فاشل أو لقطة. ومواصفة الشريحة تُجمَّد بعد التحقق مع قسم «كما بُني»، والقواعد الدائمة التي اكتُشفت فيها تُرقّى إلى ملف القسم أو المسرد أو ADR، كي لا تصير مئة مواصفة قديمة مصدرًا ثانيًا متقادمًا للحقيقة.

### الإجراء من الاختيار إلى الدمج

| # | الخطوة | من | الدليل الذي يُغلقها |
|---|---|---|---|
| 1 | اختيار الشريحة: أول شريحة في `roadmap.md` اعتمادياتها `verified` ولا يحجبها سؤال Q | Claude يقترح، وأنت تقرّ | سطر «Now» في `STATUS.md` |
| 2 | مقابلة ثم مواصفة (القالب 2) | Claude يسأل، وأنت تجيب | مواصفة حالتها `ready` بلا علامات توضيح |
| 3 | أمثلة رقمية محلولة لمنطق المال تكتبها بنفسك: بيع بالليرة وكلفته بالدولار، دفعة جزئية، مرتجع | أنت | أمثلة في قسم قواعد العمل تتحول إلى اختبارات |
| 4 | جلسة جديدة أو `/clear`، وفرع جديد | أنت | حالة git نظيفة |
| 5 | خطة في plan mode للشرائح الحساسة (القالب 5)؛ تُقرأ كاملة وتُصحَّح قبل التنفيذ | Claude، وأنت تقرّ | خطة معتمدة |
| 6 | اختبارات القبول أولًا في commit مستقل، مع التأكد أنها تفشل | Claude | commit الاختبارات |
| 7 | التنفيذ حتى يخضرّ الفحص السريع، و commit عند كل أخضر | Claude | مخرجات `scripts/verify fast` |
| 8 | تحقق كما يفعل المستخدم: `/verify` حيث يعمل، أو لقطات واختبارات golden بالعربية RTL | Claude | لقطة أو فرق golden |
| 9 | مراجعة بسياق جديد: `/code-review` أو الوكيل reviewer مقابل المواصفة (القالب 6) | وكيل لم يشاهد الكتابة | قائمة ملاحظات |
| 10 | إصلاح الحقيقي من الملاحظات، ورفض الباقي بسبب مكتوب | Claude، وأنت تقرر | فرق الإصلاح |
| 11 | الإغلاق (القالب 7): الفحص الكامل، تحديث الحالة والسجل والوثائق الدائمة التي تغيّرت حقيقتها | Claude | مخرجات `scripts/verify full` |
| 12 | commit ثم push للفرع ثم pull request؛ و CI يشغّل الأوامر نفسها | Claude، بإذن الدفع | فحص CI أخضر |
| 13 | مراجعتك بحسب درجة الخطر، ثم الدمج بيدك | أنت | الدمج |

الخطوة 6 بديل عملي عن وصفة TDD التي كانت في مقال 2025 ولم تعد منشورة في صفحة الوثائق: ما دامت الاختبارات في commit سابق، يُتحقق في المراجعة بأمر `git diff --stat` من أن مجلد الاختبارات لم يتغير في commit التنفيذ (استنتاج). والخطوة 10 مقصودة: «إن أصلحت كل ملاحظة انتهيت بطبقات تجريد زائدة واختبارات لحالات لا تحدث» ([Best practices](https://code.claude.com/docs/en/best-practices)).

عمق مراجعتك يتبع الخطر، على غرار الدرجات الثلاث في مقال دورة التطوير: في الاستكشاف يراجع الناس المخرجات، وفي الروتيني نتائج الاختبارات والملاحظات، وفي الحرج (ومثاله المدفوعات والمصادقة) كل خطوة من المواصفة إلى الإصدار ([AI-native SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start)، كما نُقل). تطبيقه على «محلّي» (استنتاج): اقرأ كل سطر في ما يمس حساب المال وسعر الصرف وقيود الدفتر وسجل العمليات والترحيلات وحل تعارض المزامنة والصلاحيات وملفات الإعداد؛ وفي الشاشات وشيفرة الربط اقرأ فرق الاختبارات والملخص وافحص عيّنة. وابدأ دائمًا بفرق مجلد الاختبارات، فاختبار أُضعف يُبطل كل ما بعده. ولا تكتفِ بملخص Claude للـ pull request: دليل Fable 5.2 يذكر أن ملخصه الختامي «كثيرًا ما أغفل تغييرات صغيرة» ([Prompting Claude Fable 5.2](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2))، ولا قول مماثل عن Opus 5.6، لكن قراءة الفرق أسلم في الحالين.

## روتين الجلسة: مهمة واحدة لكل جلسة، و git شبكة الأمان الوحيدة الموثوقة

الجدول يجمع ما تقوله Anthropic عن إدارة الجلسة في ثلاث لحظات. البنود التي تذكر ملفات «محلّي» بأسمائها تطبيق للباحثين على روتين الجلسة في تجارب Anthropic (قراءة ملف التقدّم وسجل git، ثم اختبار أساسي قبل العمل الجديد، ثم إنهاء بشيفرة صالحة للدمج).

| اللحظة | ما تفعله | السند |
|---|---|---|
| البداية | اختر النموذج و effort قبل أول رسالة، ولا تغيّرهما في منتصف الجلسة | [Best practices](https://code.claude.com/docs/en/best-practices) |
| البداية | جلسة جديدة أو `/clear` لكل مهمة، وسمِّ الجلسة الطويلة بـ `/rename` لتعود إليها | [Best practices](https://code.claude.com/docs/en/best-practices) |
| البداية | تأكد أن حالة git نظيفة وأنك على فرع لا على الفرع الرئيسي | [How Anthropic teams use Claude Code](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf) |
| البداية | القالب 1: قراءة `STATUS.md` وسجل git وتشغيل الفحص السريع قبل أي عمل جديد | [Effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) |
| أثناء العمل | راقب الدقيقة الأولى، واضغط `Esc` لحظة الانحراف | [Best practices](https://code.claude.com/docs/en/best-practices) |
| أثناء العمل | بعد تصحيحين فاشلين: `/clear` وطلب جديد أفضل، لا تصحيح ثالث | [Best practices](https://code.claude.com/docs/en/best-practices) |
| أثناء العمل | commit عند كل فحص سريع أخضر، وقبل أي `/rewind` | [Checkpointing](https://code.claude.com/docs/en/checkpointing) |
| أثناء العمل | `/btw` للسؤال الجانبي كي لا يدخل تاريخ المحادثة | [Best practices](https://code.claude.com/docs/en/best-practices) |
| أثناء العمل | اطلب الدليل: الأمر ومخرجاته أو اللقطة | [Best practices](https://code.claude.com/docs/en/best-practices) |
| أثناء العمل | إن بدت الجلسة مكلفة: `/usage` ثم `/context` لترى ما حُمّل | [Manage costs](https://code.claude.com/docs/en/costs) |
| أثناء العمل | `ultrathink` لدور واحد صعب بدل رفع effort للجلسة كلها | [Model configuration](https://code.claude.com/docs/en/model-config) |
| النهاية | القالب 7: الفحص الكامل مرة، مراجعة بسياق جديد، تحديث الحالة والسجل، commit ثم push ثم pull request | [Effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)؛ [AI-native SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start) |
| النهاية | ما صحّحته مرتين يصير سطرًا في CLAUDE.md أو قاعدة مسار | [Memory](https://code.claude.com/docs/en/memory) |
| النهاية | اقرأ فرق مجلد الاختبارات أولًا، ثم الفرق كله بحسب درجة الخطر | استنتاج |

### إدارة السياق صارت مسألة جودة وكلفة لا مسألة بقاء

مبدأ 2025 ما زال صحيحًا: السياق «مورد محدود بعوائد متناقصة»، والهدف «أصغر مجموعة من الرموز عالية الإشارة»، وكلما كثرت الرموز ضعفت قدرة النموذج على استرجاع ما فيها بدقة ([Effective context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)، كما نُقل). ما تغيّر في 2026 هو الدافع: «مع نافذة مليون رمز في معظم النماذج الحالية وضغط تلقائي قبل امتلائها، نادرًا ما ينفد السياق. لكنك ما زلت تدفع ثمن سياق لا تحتاجه»، فجلسة جمعت ثلاث مهام لا علاقة بينها «تعيد قراءة الثلاث في كل دور من الرابعة» ([Best practices](https://code.claude.com/docs/en/best-practices)).

قواعد القرار كما ينقلها مقال «تعظيم قيمة جلساتك» (14 آب 2026): `/clear` حين تبدأ شيئًا جديدًا؛ `/compact` مع تركيز («احتفظ بتغييرات API وأوامر الاختبار») حين ينتهي جزء سابق من المهمة نفسها، ويُفضَّل قبل استراحة؛ `/rewind` لا الضغط حين تسوء الأدوار الأخيرة لأنه «يقطع تلك الأدوار من النهاية فقط»؛ ووكيل فرعي للعمل الصاخب، مع أنه للمهام الصغيرة «مجرد عبء» ([Maximizing the value of your sessions](https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions)، كما نُقل). ويمكن التحكم بما تحتفظ به الملخصات عبر قسم «Compact instructions» في CLAUDE.md ([Manage costs](https://code.claude.com/docs/en/costs)). ووثائق الموجّهات تذهب أبعد: النماذج الحديثة «فعّالة جدًا في اكتشاف الحالة من نظام الملفات»، فالبدء بنافذة جديدة قد يتفوق على الضغط ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)). لهذا كانت ملفات الحالة في القسم الثاني أهم من أي مهارة في إدارة المحادثة.

تفصيل الضغط التلقائي على نماذج المليون رمز غير محسوم بين ثلاث روايات: صفحة أفضل الممارسات تقول إنه يحدث تلقائيًا «قبل الامتلاء»؛ وصفحة إعداد النموذج كما نُقلت تقول إن الافتراضي `auto` يساوي 400 ألف، فتُضغط الجلسة قرب 367 ألف رمز، وإن `/autocompact 1M` يلغي ذلك ([Model configuration](https://code.claude.com/docs/en/model-config))؛ ومقال الجلسات كما نُقل يقول إنه «ليس مفعَّلًا افتراضيًا لنماذج المليون» وإن `/autocompact 200k` يعيده. الأرجح أنها الحقيقة نفسها عند عتبات مختلفة أو في إصدارات مختلفة، لكن ذلك لم يُتحقق منه. عمليًا: لا تعتمد على الضغط، واجعل الجلسة مهمة واحدة.

### plan mode و `/rewind`: راجع قبل التنفيذ، وتراجع بدل أن تصارع

plan mode «للتغييرات التي تريد مراجعتها أولًا»: Claude يبحث ويقترح دون تعديل، ثم تقرّ ([Common workflows](https://code.claude.com/docs/en/common-workflows)). وهو يحمي من «إعادة عمل مكلفة حين يكون الاتجاه الأول خاطئًا» ([Manage costs](https://code.claude.com/docs/en/costs))، ودورة Claude Academy توصي بألا تتصفح الخطة تصفحًا وأن تصحّحها هي بدل تنظيف آثار التنفيذ ([Steering long sessions](https://academy.claude.com/courses/claude-code-in-action/steering-long-sessions)، كما نُقل). ملاحظة الباحثين: الصفحة الحالية لم تعد تحمل قسمًا باسم «استكشف ثم خطّط ثم نفّذ»، فالخطة أداة للتغييرات التي تستحق المراجعة لا طقس لكل مهمة. في «محلّي» تستحقها الشرائح التي تمس المخطط أو المزامنة أو المال.

`/rewind` (أو `Esc` مرتين) يرجع بالشيفرة أو المحادثة أو كليهما، وهذا «يجعل تجربة المقاربة الأجرأ أولًا قليلة الخطر». لكن نقاط الاستعادة تغطي الملفات التي عدّلها Claude بأدوات الملفات فقط: الملف الذي غيّرته أوامر Bash وحدها لا يُتتبَّع، ومعظم تعديلات الوكلاء الفرعيين لا تُستعاد، والاستعادة قد تُضيع تعديلاتك اللاحقة على الملف نفسه. فهي «للاسترجاع السريع على مستوى الجلسة»، و git للتاريخ الدائم ([Checkpointing](https://code.claude.com/docs/en/checkpointing)). ونصيحة فرق Anthropic من 2025، «احفظ حالتك، دعه يعمل ثلاثين دقيقة، ثم اقبل النتيجة أو ابدأ من جديد بدل مصارعة التصحيحات»، ما زالت صالحة بصيغتها الحديثة: commit، ثم اقبل أو `/rewind` أو `/clear` مع طلب أفضل ([How Anthropic teams use Claude Code](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf)).

### الاستقلالية: auto mode مريح، ومصنِّفه يُفلت إجراءً متحمسًا من كل ستة

auto mode مصنِّف يراجع الإجراءات قبل تنفيذها ويحجب ما يراه خطرًا. هو وضع البدء المبني لجلسات الطرفية و VS Code التفاعلية منذ v2.1.283 ([Permission modes](https://code.claude.com/docs/en/permission-modes)، كما نُقل). أما تطبيق سطح المكتب فالموثّق أنه يطبّق `permissions.defaultMode` على الجلسات المحلية الجديدة، وأن الوضع المختار من المحدِّد يُحفظ لكل مجلد ويتقدم على إعداد المشروع ([Desktop](https://code.claude.com/docs/en/desktop))؛ **ولم يثبت هل auto هو وضع البدء الافتراضي فيه**، فانظر إلى المحدِّد في أول جلسة واختر بنفسك.

سبب وجود الوضع أن المستخدمين كانوا يقبلون 93% من طلبات الإذن اليدوية، أي أن الموافقة صارت آلية؛ وصفحة الوثائق تقولها بلا مواربة: «بعد الطلب العاشر تبدأ بالموافقة دون قراءة» ([Best practices](https://code.claude.com/docs/en/best-practices)). لكن أرقام Anthropic عن المصنِّف نفسه (25 آذار 2026) تمنع الاتكال عليه: معدل الحجب الخاطئ 0.4% على الاستخدام الحقيقي، و**معدل الإفلات 17% على إجراءات متحمسة حقيقية (العيّنة 52 حالة)**، وتسمّيه «الرقم الصادق»، وتقول إن الوضع «ليس بديلًا جاهزًا عن المراجعة البشرية الدقيقة على البنية عالية المخاطر» ([Claude Code auto mode](https://www.anthropic.com/engineering/claude-code-auto-mode)، كما نُقل). وفي اختبار هجومي نُشر في 22 تشرين الأول 2026 نجح مهاجم مبني على Claude Opus 5 يعرف بوجود المراقب في 65% من هجماته على الوضع الإنتاجي ([Red-teaming auto mode](https://alignment.anthropic.com/2026/red-teaming-auto-mode/)، كما نُقل)؛ ذاك وكيل معادٍ عمدًا، والرقم الأقرب لحالتك هو الـ17%.

ثلاث نتائج عملية. الأولى: auto mode يسمح افتراضيًا بـ«الدفع إلى أي فرع في المستودع الذي تعمل فيه، بما فيه الفرع الافتراضي»، ويحجب افتراضيًا الدفع القسري و `git reset --hard` و `curl | bash` والنشر والترحيلات الإنتاجية ودمج pull request لم يوافق عليه إنسان ([Permission modes](https://code.claude.com/docs/en/permission-modes)، كما نُقل). فقاعدة «لا commit على الفرع الرئيسي» تُفرض بقاعدة `ask` على `git push` وبقاعدة حماية للفرع على GitHub، لا تُفترض. الثانية: الحدّ الذي تقوله في المحادثة («لا تدفع قبل أن أراجع») يحترمه المصنِّف لكنه «قد يضيع عند ضغط المحادثة، فكل ما يهم مكانه قاعدة deny» ([Best practices](https://code.claude.com/docs/en/best-practices)). الثالثة (استنتاج): الترحيل على أي بيانات حقيقية، وتوقيع الإصدارات، ونشر خادم المزامنة لا تُترك للمصنِّف أبدًا؛ اجعلها مهارات عليها `disable-model-invocation: true` وشغّلها بيدك. و `bypassPermissions` «لا معنى له إلا في حاوية تُرمى» ([Best practices](https://code.claude.com/docs/en/best-practices)).

إضافة اعتمادية جديدة حالة خاصة. المسموح افتراضيًا هو تثبيت الاعتماديات المصرَّح بها في ملفات القفل والبيانات، لا إضافة حزمة جديدة. توصية الباحثين: قاعدة `ask` على أوامر الإضافة، وأن يذكر Claude اسم الحزمة وإصدارها وسبب الحاجة، وأن تتحقق من وجودها قبل أول تثبيت، فقد وثّق بحث أكاديمي من طرف ثالث أن نماذج توليد الشيفرة توصي أحيانًا بحزم غير موجودة ([USENIX Security 2025](https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen)؛ لم تُراجَع أرقامه من نص الورقة).

للتشغيل دون مراقبة خمسة أسئلة قبل الإقلاع: هل يعرف كيف يبدو الإنجاز؟ هل يستطيع فحص عمله؟ ما المسموح له بلمسه؟ ما الذي يوقفه (سقف أدوار أو إنفاق)؟ أين تذهب النتيجة ومن يوقّع؟ مع وصيتين: «راقب التشغيلات الأولى لأي شيء جديد قبل أن تثق به دون مراقبة»، واحمِ الفرع الرئيسي بقاعدة لا تستطيع المهمة تجاوزها. والفشل النموذجي: «تكتشف في الصباح أنه قضى الليل كله يبني على افتراض خاطئ» ([Best practices](https://code.claude.com/docs/en/best-practices)). تطبيق سطح المكتب تفاعلي فقط، بلا `claude -p`، وبديله المهام المجدولة المحلية التي تعمل ما دام التطبيق مفتوحًا والحاسوب مستيقظًا ([Desktop scheduled tasks](https://code.claude.com/docs/en/desktop-scheduled-tasks)).

أما تعدد الوكلاء فالحد الأدنى يكفي مطوّرًا منفردًا: جلسة كاتبة ومراجِع بسياق جديد. agent teams تجريبية ومعطلة افتراضيًا ومتاحة في CLI لا في سطح المكتب، وتستهلك نحو سبعة أضعاف رموز الجلسة العادية حين يعمل الزملاء في plan mode، و«للمهام المتسلسلة وتعديلات الملف الواحد والعمل كثير الاعتماديات، جلسة واحدة أو وكلاء فرعيون أفعل» ([Agent teams](https://code.claude.com/docs/en/agent-teams)؛ [Manage costs](https://code.claude.com/docs/en/costs)). وعُدّة المولِّد والمقيِّم الكاملة في تجربة Anthropic كلّفت 200 دولار وست ساعات مقابل 9 دولارات وعشرين دقيقة للتشغيل المنفرد (على Opus 4.5)، والمقيِّم «يستحق كلفته حين تقع المهمة خارج ما ينجزه النموذج الحالي منفردًا بثقة» ([Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)، كما نُقل). استنتاج: احجز مقيِّمًا مستقلًا يستعمل التطبيق كمستخدم للشاشات العربية والإيصالات، حيث لا تحكم الاختبارات على الجودة.

## الجودة تأتي من اختبارات لا يستطيع Claude إضعافها ومن مراجِع لم يشاهد الكتابة

الجملة المؤسِّسة: «Claude يتوقف حين يبدو العمل منتهيًا. إن لم يكن عنده ما يشغّله ليعرف هل انتهى فعلًا، فكل ما يملكه هو أنه يبدو منتهيًا. وعمليًا هذا يجعلك أنت مجموعة الاختبارات». ودرجات صرامة الفحص أربع: في الطلب نفسه («شغّل اختبارات كذا بعد التعديل واستمر حتى تنجح»)؛ ثم `/goal <condition>` يفحصه نموذج منفصل بعد كل دور؛ ثم hook عند `Stop` يعيد Claude إلى العمل؛ ثم «شخص لم يكتب الشيفرة»، أي `/code-review` في وكيل لم يرَ محادثتك ([Best practices](https://code.claude.com/docs/en/best-practices)). تنبيه على `/goal`: مقيِّمه «لا يشغّل أوامر ولا يقرأ ملفات بنفسه»، فالشرط يجب أن يكون شيئًا تُثبته مخرجات Claude ([Goal](https://code.claude.com/docs/en/goal))؛ فلعمل المال والترحيلات اقرنه بـ hook من نوع `command` أو بـ CI (استنتاج).

السبب العميق لفصل الكاتب عن الحَكَم موثّق في تجارب Anthropic: الوكلاء يقيّمون عملهم «بمدحه بثقة» ولو كان متوسطًا، و Claude «مراجِع جودة ضعيف من دون تهيئة»، يجد المشكلة ثم يقنع نفسه بالموافقة، وضبط مقيِّم مستقل متشكك «أيسر بكثير» من جعل المولِّد ناقدًا لنفسه ([Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)، كما نُقل). ومن مشروع المترجم (نحو ألفي جلسة) ثلاثة دروس تنطبق مباشرة: «المهم أن يكون مدقِّق المهمة شبه كامل، وإلا حلّ Claude المشكلة الخطأ»؛ والميزات الجديدة «كثيرًا ما كسرت وظائف قائمة»، فشغّل مجموعة القبول كلها لا فحوص الشريحة الحالية وحدها قبل وسم أي شيء `verified`؛ وصمّم مخرجات الاختبار لـ Claude: أسطر قليلة على الشاشة، التفاصيل في ملف سجل، وكلمة ERROR مع السبب في السطر نفسه ([Building a C compiler](https://www.anthropic.com/engineering/building-c-compiler)، كما نُقل). وإن تجاوزت الاختبارات نحو دقيقتين فجِد مجموعة فرعية أسرع ([AI-native SDLC](https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start)، كما نُقل).

### التحقق من الواجهة على Android و Windows هو الفجوة الأكبر في الإرشاد المنشور

كل دراسات الحالة الطويلة من Anthropic تطبيقات ويب اختُبرت بأتمتة المتصفح، ومترجم، وحالّ علمي، ونقل لغة. لم يُعثر على مصدر منها يصف تطبيق هاتف أو سطح مكتب Windows كبيرًا بُني من الصفر عبر Claude Code، ولا تطبيقًا يعمل دون اتصال وثقيل المزامنة. المتاح من أسطح «شغّل وانظر»، وكله من مقتطفات بحث لا من صفحات كاملة: لوحة المتصفح في تطبيق سطح المكتب لتطبيقات الويب، وتحكّم سطح المكتب بمحاكي iOS، و computer use الذي يغطي macOS و Windows في تطبيق سطح المكتب ويقتصر على macOS في CLI ([Desktop](https://code.claude.com/docs/en/desktop)؛ [Computer use](https://code.claude.com/docs/en/computer-use)). لا توثيق لتشغيل محاكي Android، ولم يُتحقق هل يستطيع computer use على Windows تشغيل نافذة محاكٍ بثبات.

النتيجة العملية لـ«محلّي» (استنتاج): البديل المحايد تقنيًا هو اختبارات لقطات و golden يشغّلها مشغّل الاختبارات نفسه بالعربية RTL، ويُعامَل سؤال «كيف سيختبر Claude التطبيق كما يختبره مستخدم على كل منصة؟» معيارًا حاسمًا في ADR اختيار التقنية. تقنية تتيح تشغيل الواجهة في متصفح أو في اختبارات لقطات حتمية تعطي Claude عينين؛ وتقنية لا تتيح ذلك تجعلك أنت العينين في كل شاشة من مئات الشاشات. وتُولَّد ملفات golden على منصة ثابتة واحدة (صورة CI) لأن العرض يختلف بين المنصات؛ توثيق Flutter، كمثال على تقنية واحدة، ينبّه إلى أن الخطوط قد تُعرض بشكل مختلف بين المنصات ([Flutter](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)).

### الاختبارات عقد لا يعدّله من ينفّذ

إرشاد Anthropic عن الاختبارات قليل ومتسق: ابدأ من اختبار فاشل، والاختبارات تعريف الإنجاز، ولا يُسمح للوكيل بحذفها أو تعديلها ليخضرّ البناء، واطلب حلًّا عامًّا لا مفصّلًا على الحالات ([Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)). ولم يُعثر على إرشاد منها خاص باختبارات الخصائص أو golden أو الترحيلات أو تعارض المزامنة؛ ما يلي عنها من مصادر هندسية عامة واستنتاج.

دليل من طرف ثالث يبرر الحذر: دراسة على 86,156 رقعة اختبار من 33,596 pull request كتبها وكلاء (منهم Claude Code) وجدت أن **80.2% من رقع الاختبار فيها إشارات تحقق ضعيفة أو لا إشارات صريحة**، وخلصت إلى أن عدد ملفات الاختبار يبالغ كثيرًا في تقدير قوة التحقق ([arXiv 2606.18168](https://arxiv.org/abs/2606.18168)؛ قُرئ عبر جلب ملخِّص، وبلا أرقام خاصة بكل وكيل). فوجود ملف اختبار ليس دليلًا، ومراجعتك تبدأ بالتأكيدات داخل الاختبارات.

التوازن المقترح لتطبيق مال يعمل دون اتصال (استنتاج على هرم الاختبارات المعروف، [Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html)): الأغلبية على مستوى النطاق بلا إدخال وإخراج (حساب المال، التسعير، دفتر الديون، آلة حالات IMEI)؛ وطبقة تكامل متينة على محرك قاعدة البيانات المحلي الحقيقي (المستودعات، الترحيلات، طابور المزامنة)؛ وطبقة رقيقة من طرف إلى طرف لرحلات حرجة قليلة: بيع بعملة ودفع بأخرى، مرتجع، بيع دون اتصال ثم مزامنة، جهازان يبيعان الـ IMEI نفسه. واختبارات الخصائص تُكتب ثوابتَ يصعب على المنفِّذ إرضاؤها بالتحايل: مجموع الأجزاء الموزّعة يساوي المبلغ الأصلي؛ رصيد الدفتر يساوي مجموع قيوده؛ القيد العكسي يعيد كل رصيد مشتق إلى قيمته السابقة؛ الـ IMEI في حالة واحدة في أي لحظة؛ إعادة تطبيق عملية المزامنة نفسها مرتين لا تغيّر القاعدة؛ وتطبيق سجلّي جهازين بأي ترتيب ينتهي إلى الحالة نفسها.

حواجز ضد أنماط الفشل الموثّقة (استنتاج): حماية اختبارات القبول وملفات golden ولقطات المخطط بـ hook وقواعد `Edit(...)`، وجعل CI يفشل حين ينقص عدد الاختبارات أو تُضاف علامات تخطٍّ؛ وقاعدة في CLAUDE.md أن شيفرة القاعدة والمال والمزامنة تُختبر على المحرك المحلي الحقيقي وأن المحاكاة مسموحة عند حدّ الشبكة فقط؛ ومجموعة خصائص محجوزة لا يُطلب من جلسة التنفيذ إنجاحها.

### ثماني قواعد نطاق تُرمَّز أنواعًا واختبارات وبنود مراجعة

هذه قواعد مرشّحة صاغها الباحثون. لكل منها أساس من مصدر هندسي موثوق من طرف ثالث، ولا شيء منها من Anthropic. هي بالضبط «القرارات غير الموجودة في المستودع» التي مكانها CLAUDE.md أو قاعدة مسار، وما لا يقبل استثناء منها يُرقّى إلى hook وقيد في قاعدة البيانات وفحص في CI.

| القاعدة | نصها المختصر | أساسها |
|---|---|---|
| المال | نوع واحد: عدد صحيح بالوحدة الصغرى مع رمز العملة. لا فاصلة عائمة في أي مسار مال. وضع التقريب مسمّى في كل عملية. عدد الخانات من جدول لكل عملة لا رقم 2 ثابتًا | الفاصلة العائمة الثنائية لا تمثّل 1.1 و2.2 بدقة والفروق تتراكم ([Python decimal](https://docs.python.org/3/library/decimal.html))؛ الوحدة الصغرى بلا كسور ([Stripe](https://docs.stripe.com/currencies)) |
| العملتان | كل سطر يحفظ المبلغ الأصلي وعملته وسعر الصرف المستخدم والمبلغ المحوَّل، مجمَّدة لحظة العملية | استنتاج يوافق غرض معيار IAS 21؛ نص المعيار لم يُقتبس |
| الدفتر وسجل العمليات | إلحاق فقط على مستوى القاعدة. التصحيح قيد عكسي أو قيد فرق مربوط بالأصل. الأرصدة مشتقة من القيود | القيد العكسي «يحفظ التاريخ» والاستبدال «يُضيعه» ([Fowler](https://martinfowler.com/eaaDev/AccountingNarrative.html))؛ المقال يعرض الخيارات ولا يفرض أحدها |
| IMEI | قيد تفرّد، وآلة حالات صريحة تُسجَّل انتقالاتها أحداثًا. الوحدة لا تُباع مرتين، وهذا أهم تعارض مزامنة يُصمَّم ويُختبر | استنتاج بلا مصدر مقتبس |
| المزامنة | كل عملية من العميل تحمل معرّفًا فريدًا يولّده العميل وتُطبَّق مرة واحدة على الأكثر. لكل كيان قاعدة تعارض صريحة مختبَرة. ما لا يُحل آليًا يُعرض على إنسان | مفاتيح عدم التكرار ([Stripe](https://stripe.com/blog/idempotency))؛ المخزن المحلي مصدر الحقيقة ([Android](https://developer.android.com/topic/architecture/data-layer/offline-first)) |
| الوقت | لا ترتيب للأحداث المالية ولا حل تعارض بساعة الجهاز وحدها. يُحفظ وقت الجهاز ووقت استلام الخادم وعدّاد منطقي. التخزين بـ UTC | الطوابع الزمنية «غير آمنة أساسًا» للترتيب ([aphyr](https://aphyr.com/posts/299-the-trouble-with-timestamps)) |
| الترحيلات | إلى الأمام فقط، لا تُعدَّل بعد النشر. لقطة مخطط مصدَّرة لكل إصدار. اختبار ترحيل من كل إصدار منشور ببيانات تمثيلية. لا بديل مدمّرًا في بناء الإصدار | «اختبر ترحيلاتك»؛ البديل المدمّر «يحذف كل البيانات نهائيًا» ([Android Room](https://developer.android.com/training/data-storage/room/migrating-db-versions))؛ حدود ALTER TABLE ([SQLite](https://www.sqlite.org/lang_altertable.html)) |
| RTL والأرقام | الاتجاه من اللغة. اختبارات golden بالعربية. النصوص المختلطة (IMEI، أرقام الهواتف، الأسعار مع رمز العملة) تُعزل بمحارف العزل. قرار مسجَّل بأي أرقام تُعرض، والإدخال يقبل المجموعتين | استخدم RLI و LRI وتجنّب RLE و LRE ([W3C](https://www.w3.org/International/questions/qa-bidi-unicode-controls))؛ نظام الترقيم من بيانات اللغة ([UTS #35](https://www.unicode.org/reports/tr35/tr35-numbers.html)) |

في قاعدة الوقت تعارض بين مصدرين يُحسم بتقسيم: توثيق Android يصف «آخر كتابة تفوز» بطوابع الجهاز بأنه المقاربة الشائعة للهواتف، ومصدر الأنظمة الموزعة يعدّها غير آمنة. التوفيق (استنتاج): تُحصر في بيانات مرجعية قابلة للتعديل قليلة الخطر كتفاصيل الزبون، وتُمنع كليًا عن المال والديون وحركات المخزون وسجل العمليات، وهذه أصلًا إلحاق فقط فتُدمج بالاتحاد.

### المراجعة طبقات، والمتاح لمطوّر منفرد أربع منها

`/code-review` المحلي «يعمل على أي خطة»، ويراجع في وكيل خلفي له نافذة سياق خاصة، وهدفه الافتراضي commits الفرع المتقدمة على الفرع الافتراضي مع التغييرات غير المودَعة. عند `low` يبلّغ عمّا هو أوثق منه فتقل الإنذارات الكاذبة، ومن `medium` إلى `max` تتسع التغطية. وتحذير: `--fix` من مراجعة خلفية يطبّق تعديلاته خارج نقاط استعادة جلستك، فالرجوع عنها بـ git ([Review locally](https://code.claude.com/docs/en/code-review-local)). ملف `REVIEW.md` في جذر المستودع يحمل قواعد المراجعة وحدها، ويتبعه `/code-review` المحلي منذ v2.1.333، وأقسام مثاله الرسمي: ما معنى «مهم» هنا، سقف للملاحظات الصغيرة، ما لا يُبلَّغ عنه، وما يُفحص دائمًا ([Customize Code Review](https://code.claude.com/docs/en/code-review-customize)). بنود «يُفحص دائمًا» المقترحة لـ«محلّي» (استنتاج): لا فاصلة عائمة في المال؛ لا UPDATE ولا DELETE على جداول الدفتر وسجل العمليات؛ كل عملية مزامنة تحمل مفتاح عدم تكرار؛ كل تغيير مخطط معه اختبار ترحيل.

الطبقات الأخرى: `/security-review` وإضافة security-guidance (متاحة على كل الخطط، وتحتاج Python 3.7 أو أحدث) لما يمس المصادقة ونقاط المزامنة وتصدير البيانات، مع أن «لا طبقة منها تحجب الكتابة أو الـ commit» ([Security guidance](https://code.claude.com/docs/en/security-guidance))؛ و `/code-review ultra`، وهو معاينة بحثية تشغّل أسطول مراجعين في السحابة، ويستغرق من 5 إلى 15 دقيقة، وله ثلاث تشغيلات مجانية لمرة واحدة ثم «عادةً من 5 إلى 25 دولارًا» بحسب حجم التغيير ([Ultrareview](https://code.claude.com/docs/en/ultrareview))، فاحجزه لدمج أول مخطط فيه مال ولبروتوكول المزامنة ولإطار الترحيلات؛ و GitHub Action الرسمي `anthropics/claude-code-action@v1` لتشغيل إضافة المراجعة على كل pull request برمز `CLAUDE_CODE_OAUTH_TOKEN` المتاح لخطط Pro وما فوقها ([GitHub Actions](https://code.claude.com/docs/en/github-actions)). أما خدمة Code Review المُدارة و Claude Approvals فلخطط Team و Enterprise، وتنبيه الخدمة نفسها يصلح لكل مراجعة آلية: «مراجعة بلا ملاحظات لا تعني أن شيفرتك خالية من الأخطاء أو آمنة» ([Code Review](https://code.claude.com/docs/en/code-review)).

و CI يشغّل الأوامر المكتوبة في CLAUDE.md بنصها. مهمة الاختبارات هي الفحص الإلزامي للدمج، ومهمة مراجعة Claude استشارية، لأن المراجعة «تعمل من قراءة الفرق والشيفرة المحيطة به، دون بناء شيفرتك أو تشغيلها» ([Code Review](https://code.claude.com/docs/en/code-review)). وعلى الفرع الرئيسي قاعدة حماية تشترط pull request وفحص CI وتمنع الدفع القسري وتشمل المالك نفسه (استنتاج؛ صفحة GitHub عن حماية الفروع لم تُفتح مباشرة، والمعلومة من مقتطفات بحث).

### أنماط الفشل المعروفة وعلاج كل منها

معظم هذه الأنماط توثّقه Anthropic نفسها، ودراسة من طرف ثالث (مختبر DAPLab في جامعة كولومبيا، 8 كانون الثاني 2026، على أدوات ونماذج أقدم) تضيف أن الوكلاء «يكتمون الأخطاء بالقدر الذي يكفي ليعمل التطبيق» وأن الإخفاقات صامتة غالبًا ([DAPLab](https://daplab.cs.columbia.edu/general/2026/01/08/9-critical-failure-patterns-of-coding-agents.html)، كما نُقل). العلاجات تطبيق للباحثين.

| نمط الفشل | العلاج في «محلّي» |
|---|---|
| إعلان الإنجاز قبل أوانه | فحص سريع في hook عند `Stop`؛ دليل في التقرير؛ CI إلزامي |
| بدائل وهمية: TODO، قيم افتراضية ثابتة، دوال فارغة | بوابة بحث في CI على الشيفرة غير الاختبارية التي غيّرها الـ pull request؛ اختبار قبول لكل بند في المواصفة |
| ابتلاع الأخطاء وبدائل صامتة | قاعدة: شيفرة المال والدفتر والترحيل والمزامنة تفشل بصوت عالٍ، بلا التقاط ثم متابعة وبلا قيمة افتراضية عند فشل التحليل؛ بند في `REVIEW.md` |
| منطق أعمال معقول الشكل وخاطئ | أمثلة رقمية محلولة تكتبها أنت وتتحول إلى اختبارات قبل التنفيذ |
| واجهات برمجية مختلَقة | فحص الأنواع والبناء ضمن الفحص السريع؛ «اقرأ مصدر المكتبة أو وثائقها قبل استخدام واجهة لم تُستخدم في هذا المستودع» |
| تكرار المنطق وانحراف الأعراف | نوع مال واحد ووحدة واحدة لكتابة الدفتر، مسمّيان في CLAUDE.md نقطتَي دخول وحيدتين؛ تدقيق تكرار دوري |
| توسّع النطاق | مهمة صغيرة لكل جلسة؛ «الإصلاح فقط»؛ قراءة الفرق |
| اختبارات ضعيفة | قراءة فرق الاختبارات أولًا؛ اختبارات خصائص وترحيل لا تُرضى بالتحايل |
| إجراء مدمّر متحمس | قواعد deny و hooks للقليل الذي لا يُعكس؛ git للباقي |

العلاجات على مستوى الصياغة تتبع النموذج وتُعاد مراجعتها عند تغييره. البوابات الحتمية لا تحتاج ذلك.

## عادات توقّف عنها: نصائح كُتبت لنماذج أقدم

تقدّم صفحة أفضل الممارسات جدولها بهذه العبارة: «كل واحدة من هذه كانت نصيحة جيدة حين كُتبت. معظمها كان التفافًا على شيء لم يكن النموذج يفعله بثبات بعد» ([Best practices](https://code.claude.com/docs/en/best-practices)). والسبب أن النماذج الحالية تتبع التعليمات بدقة وحرفية أكبر، فالنص القديم ليس رموزًا مهدورة فقط وإنما يُفسد السلوك (بحسب مرجع التدقيق المضمَّن، ملف `shared/prompt-audit.md`). الصفوف التي سندها «المرجع المضمَّن» ليس لها رابط عام، وتستطيع قراءتها في نسخة Claude Code عندك.

| العادة القديمة | ما يُقال الآن | البديل | السند |
|---|---|---|---|
| «السياق قيدك الأول، أدِره بصرامة» | نافذة المليون والضغط التلقائي يجعلان النفاد نادرًا | `/clear` بين المهام للجودة والكلفة | [Best practices](https://code.claude.com/docs/en/best-practices) |
| IMPORTANT و YOU MUST والحروف الكبيرة | النماذج الحالية تتبع السطر العادي، وتكديس التشديد يجعلها تفرط في تطبيق القاعدة | سطر عادي مع سببه؛ أو hook؛ أو ملف أقصر | [Best practices](https://code.claude.com/docs/en/best-practices)؛ [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) |
| «think hard» و«think step by step» و«be thorough» | نص عادي لا كلمات مفتاحية؛ لا ترفع التفكير فوق مستوى effort | effort؛ و `ultrathink` لدور واحد | [Best practices](https://code.claude.com/docs/en/best-practices) |
| «واصل»، «لا تتكاسل»، «كرّر حتى تنتهي» | النماذج الحالية تواصل المهمة المتفق عليها دون تذكير | فحص يشغّله؛ `/goal` أو hook عند `Stop` للتشغيل غير المراقَب | [Best practices](https://code.claude.com/docs/en/best-practices) |
| وصف المعمارية وتخطيط الملفات في CLAUDE.md | «Claude يقرأ المستودع بنفسه» | اكتب ما ليس في المستودع فقط | [Best practices](https://code.claude.com/docs/en/best-practices) |
| وكلاء فرعيون «لحماية السياق» | نفاد السياق لم يعد المشكلة غالبًا | للتوازي والمخرجات الصاخبة والمراجعة المستقلة، مع كلفة رموز | [Best practices](https://code.claude.com/docs/en/best-practices) |
| «فوِّض لوكيل فرعي لتحصل على جواب أفضل» | التفويض لا يحسّن الجواب | مراجِع جديد السياق لأنه لم يرَ استدلالك | [Best practices](https://code.claude.com/docs/en/best-practices) |
| «تحقق من عملك قبل الانتهاء»، «راجع جوابك مرتين» | على Opus 5 «احذف هذه التعليمات»: تسبّب تحققًا زائدًا | سطر يسمّي فحصًا محددًا وفشلًا لا تُظهره نتائج الأدوات يبقى | [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)؛ وامتداده إلى 5.5 و5.6 من المرجع المضمَّن |
| سكربت خطوات (STEP 1، STEP 2) لمهمة تحتاج حكمًا | «فضّل التعليمات العامة على الخطوات الإلزامية» | النتيجة والقيود وطريقة التحقق؛ الترقيم حيث يهم الترتيب فقط | [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) |
| «كن موجزًا»، «ضحِّ بالنحو للإيجاز» قواعدَ عامة | Opus 5.6 موجز أصلًا ويطبّق قاعدة الأسلوب حرفيًا على كل ما يكتب | احذفها؛ أو احصرها بنوع نص واحد (رسائل commit مثلًا) | [Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)؛ المرجع المضمَّن |
| «إن شككت فاستخدم الأداة»، «وزّع العمل على وكلاء دائمًا» | تسبّب إفراطًا في الاستدعاء والتفويض | «استخدم الأداة حين تزيد فهمك»؛ التفويض حين يكون العمل متوازيًا أو معزولًا | [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) |
| «أظهر تفكيرك» ووسوم `<thinking>` | النماذج ذات مصنّفات الأمان قد ترفض طلب كتابة الاستدلال | التفكير التكيفي مع effort | [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) |
| تحوّطات «حاول»، «إن أمكن» | تُقرأ حرفيًا إذنًا بالتقصير | «ضمِّن ملخصًا» بدل «حاول تضمين ملخص» | المرجع المضمَّن |
| «كن حذرًا جدًا» بلا تحديد | يطيل التفكير ويترك أجوبة ناقصة دون تسمية خطر | سمِّ الخطر والإجراء: «حذف السجلات لا يُعكس؛ أكّد المعرّفات أولًا» | المرجع المضمَّن |
| قاعدة دائمة من عثرة جلسة واحدة | «فخ الحداثة» | أضف عند التكرار الثاني | المرجع المضمَّن؛ [Memory](https://code.claude.com/docs/en/memory) |
| «Safe YOLO» بتخطي الأذونات، وقوائم سماح مبنية يدويًا | auto mode هو الوسط الافتراضي؛ التخطي لحاوية تُرمى فقط | auto mode مع قواعد deny صغيرة | [Best practices](https://code.claude.com/docs/en/best-practices) |
| حلقات إعادة الطلب الخارجية (Ralph loop) | سقالة تقل الحاجة إليها مع تحسّن النماذج | `/goal` و `/loop` المبنيّان | [Long-running Claude](https://www.anthropic.com/research/long-running-claude) |
| سياق جديد إجباري لكل ميزة، ودورات عمل مصغّرة | أُسقطا مع Opus 4.5 و4.6 | التقسيم لقابلية التحقق والمراجعة | [Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps) |
| إصلاح كل ملاحظة يذكرها المراجِع | ينتهي بتجريد زائد واختبارات لحالات لا تحدث | أصلح ما يمس الصحة، وارفض الباقي بسبب | [Best practices](https://code.claude.com/docs/en/best-practices) |
| تصحيح ثالث في محادثة فيها محاولتان فاشلتان | يضيف إلى سياق يعيد Claude قراءته | `/clear` وطلب واحد يحمل ما تعلّمته | [Best practices](https://code.claude.com/docs/en/best-practices) |

وما لا يُحذف بالقدر نفسه من الأهمية. بحسب المرجع المضمَّن: «السياق ليس حشوًا أبدًا» (الجمهور، المنتج، حقائق البيئة، مستوى الجودة، أسباب القيود)؛ والعمليات الهشة تحتفظ بسكربتاتها الدقيقة؛ والمنع الموجَّه إلى فشل حاضر ومثبت يبقى؛ والتشديد ليس محظورًا لكنه «إصلاح مجرَّب ومحصور لتعليمة واحدة ثبت أنها مُهمَلة»؛ و«تدقيق لا يجد شيئًا يجب ألا يغيّر شيئًا». المعيار أن يستحق كل سطر مكانه، لا أن يقصر الملف. وصفحة Anthropic تختم بقاعدة تصلح لهذا التقرير كله: «إن بدأت أي نصيحة أخرى في هذه الصفحة تبدو لك عملًا شكليًا، فالأرجح أن مكانها هذا الجدول أيضًا» ([Best practices](https://code.claude.com/docs/en/best-practices)).

## على Windows 11 وتطبيق سطح المكتب: العزل ناقص، والـ hooks تحتاج PowerShell صريحًا

تطبيق سطح المكتب يشغّل المحرك نفسه ويقرأ ملفات المشروع نفسها، لكنه تفاعلي فقط ويحمل نسخته الخاصة من Claude Code التي تُحدَّث معه وقد تختلف عن أمر `claude` في الطرفية ([Desktop](https://code.claude.com/docs/en/desktop)). فأول فحص على جهازك: `/status` داخل التطبيق للتأكد أن النسخة v2.1.354 أو أحدث، وهي شرط Opus 5.6.

| الموضوع | ما تقوله الوثائق | ما تفعله |
|---|---|---|
| عزل أوامر الصدفة | «يعمل على macOS و Linux و WSL2. على Windows شغّل Claude Code في WSL2 لتستخدمه»، وهو أصلًا «ليس حدًّا أمنيًا» ([Sandboxing](https://code.claude.com/docs/en/sandboxing)) | طبقاتك على Windows الأصلي: قواعد deny، و hooks، ومصنِّف auto mode، و git. أبقِ نسخ بيانات الزبائن الحقيقية ومفاتيح التوقيع وبيانات دخول الخادم خارج مجلد المشروع |
| صدفة الـ hook | الافتراضي `bash` (أي Git Bash)، أو PowerShell إن لم يكن Git Bash مثبتًا. الصيغة التنفيذية (مع `args`) تتطلب ملف `.exe` حقيقيًا؛ ملفات `.cmd` و `.bat` التي تثبّتها npm لا تُشغَّل بلا صدفة ([Hooks](https://code.claude.com/docs/en/hooks)، كما نُقل) | اكتب السكربتات بـ PowerShell أو Node، واستدعها بـ `powershell.exe` مع `-File`، أو صرّح بـ `"shell": "powershell"` |
| أمثلة الـ hooks الرسمية | مكتوبة بـ bash وتعتمد على `jq`. وفي Git Bash ما يطبعه ملف التعريف يسبق JSON الـ hook فيُتجاهَل بصمت ([Hooks guide](https://code.claude.com/docs/en/hooks-guide)) | لا تنقلها حرفيًا. الموثّق لـ Windows هو صيغة الاستدعاء (`powershell.exe` مع `-File`) فقط؛ لم يُعثر على نسخة PowerShell رسمية لسكربتَي الحماية والتنسيق، فسكربتاتك عمل أصلي يُختبر |
| خطأ «blocking because Git Bash wasn't found» | hook فشل أو انتهت مهلته فحجب الأداة لأن Git Bash غير موجود ([Hooks guide](https://code.claude.com/docs/en/hooks-guide)) | ثبّت Git for Windows، أو اضبط `CLAUDE_CODE_GIT_BASH_PATH`، أو صرّح بـ PowerShell |
| أداتا الصدفة | Claude قد يستخدم أداة Bash أو أداة PowerShell؛ مطابقة `Bash` وحدها لا تكفي ([Hooks guide](https://code.claude.com/docs/en/hooks-guide)) | مطابِق يضم الأداتين معًا (Bash و PowerShell مفصولتين بالخط العمودي)، وقواعد الأذونات بالصيغتين `Bash(...)` و `PowerShell(...)` |
| المسارات | استيراد `@` بخطوط مائلة أمامية، والمسار بخطوط خلفية لا يُحمَّل ([Memory](https://code.claude.com/docs/en/memory)). قواعد الأذونات تطبّع المسار إلى صيغة POSIX، فالمسار `C:\Users\alice` يصير `/c/Users/alice`، فالمطلق يُكتب `//c/**/.env` ([Permissions](https://code.claude.com/docs/en/permissions)) | خطوط أمامية في كل ملفات التعليمات والقواعد |
| المهارات | `shell` الافتراضي bash، ومهارة `shell: bash` بلا Git Bash تفشل ([Skills](https://code.claude.com/docs/en/skills)، كما نُقل) | `shell: powershell` في كل مهارة تحقن مخرجات أمر |
| متغير PATH | التطبيق لا يقرأ ملفات تعريف PowerShell ([Desktop](https://code.claude.com/docs/en/desktop)) | اضبط PATH في متغيرات بيئة المستخدم أو النظام وأعد تشغيل التطبيق |
| الإعدادات | `/config` للطرفية فقط؛ في التطبيق: Settings ثم Code، والأذونات بتحرير ملفات الإعداد. لا `--allowedTools` لكل جلسة ([Desktop](https://code.claude.com/docs/en/desktop)) | كل سلوك للمشروع يُكتب في ملفات لا في أعلام |
| worktrees | زرّ لكل جلسة (مطفأ افتراضيًا) ويحتاج Git for Windows. في جلسة worktree تُقرأ الإعدادات والـ hooks والمهارات من النسخة الرئيسية، و CLAUDE.md والقواعد من الـ worktree ([Worktrees](https://code.claude.com/docs/en/worktrees)) | سكربتات الـ hooks تقرأ `cwd` من الإدخال. استخدم worktree لمهمتين مستقلتين فعلًا فقط؛ والترحيلات وملفات المخطط في جلسة واحدة |
| WSL مقابل الأصلي | ملاحظات الذاكرة التلقائية من جلسة WSL تبقى غالبًا منفصلة ([Desktop](https://code.claude.com/docs/en/desktop)) | اختر بيئة واحدة والتزمها؛ الأصلية ما لم تفرض التقنية غير ذلك |
| computer use | يغطي macOS و Windows في تطبيق سطح المكتب، و macOS فقط في CLI (مقتطفات بحث) | مرشّح لفحص عميل Windows بالنظر؛ غير مجرَّب هنا |
| agent teams | CLI فقط، والألواح المقسّمة تحتاج tmux داخل WSL ([Agent teams](https://code.claude.com/docs/en/agent-teams)) | لا تعتمد عليها |
| مسارات الشبكة | توصية بعدم تفعيل WebDAV وعدم السماح بمسارات `\\*`؛ أوامر مسارات UNC تطلب إذنًا لأنها قد ترسل بيانات اعتماد Windows ([Security](https://code.claude.com/docs/en/security)) | أبقِ المشروع على قرص محلي |
| الجلسات السحابية | تقرأ `.claude/settings.json` المودَع فقط ([Settings](https://code.claude.com/docs/en/settings)) | hooks بـ PowerShell لن تعمل هناك كما تريد (نظام تشغيل السحابة افتراض لم يُذكر في الصفحات)؛ إن نويت استخدامها فاكتب السكربتات بـ Node |

قرار WSL2 يُتخذ مع قرار التقنية (استنتاج): تشغيل Claude Code داخل WSL2 أو حاوية تطوير هو الطريق الوحيد إلى عزل الملفات والشبكة، وثمنه تعقيد أدوات بناء عميل Windows. وسلوك worktrees على Windows من جهة طول المسارات وأقفال الملفات التي تمسكها المحاكيات وخدمات البناء لم يُبحث.

## ما لم يتحقق بعد

| البند | ما نعرفه وما ينقص | كيف يُحسم |
|---|---|---|
| Opus 5.6 مقابل Fable 5.2 في البرمجة | الوثائق تسمّي Fable الأعلى قدرة؛ جدول الإعلان كما استُخرج يُظهر Opus 5.6 متقدمًا في كل اختبار. لا توفيق منشور | جرّب الاثنين على شريحة صعبة من «محلّي» قبل اعتماد Fable لأي دور |
| العزل على Windows الأصلي | صفحة العزل وصفحة أفضل الممارسات تذكران macOS و Linux و WSL2 فقط. ملخص منقول لصفحة أوضاع الأذونات ذكر Windows في فقرة مبتورة، وأحد الباحثين عدّ المسألة غير مؤكدة لأن صفحات إعداد العزل لم تُفتح | اقرأ صفحتي sandboxing و sandbox-setup، وجرّب `/sandbox` على جهازك |
| وضع الأذونات الافتراضي في تطبيق سطح المكتب | مؤكد للطرفية و VS Code منذ v2.1.283؛ للتطبيق وُثّق المحدِّد المحفوظ لكل مجلد فقط | انظر إلى المحدِّد في جلسة جديدة |
| الضغط التلقائي على نماذج المليون رمز | ثلاث روايات: تلقائي قبل الامتلاء؛ افتراضي عند 400 ألف؛ غير مفعَّل افتراضيًا | اقرأ آخر صفحة model-config، وراقب `/context` في جلسة طويلة |
| التحقق الآلي من عميلي Android و Windows الأصليين | لا إرشاد من Anthropic ولا دراسة حالة. computer use على Windows من مقتطفات بحث فقط | تجربة قصيرة ضمن جلسات قرار التقنية، ونتيجتها معيار في الـ ADR |
| واجهة عربية ووثائق إنجليزية، والطلب بالعربية | لا مصدر من أي جهة. صيغة المسرد وسياسة اللغة تركيب كامل. Global-MMLU اختبار معرفة لا برمجة | راقب أخطاء المصطلحات في أول عشر شرائح وعدّل |
| مستوى effort المناسب على Opus 5.6 | لا أرقام منشورة لـ5.6؛ القياسات لـ5.5؛ تباين بين صفحة الوثائق (`medium` يكفي) ومقال النصائح (`xhigh` للمعقد) | قارن `medium` و `high` على شريحتين متشابهتين الخطر |
| صفحات قُرئت عبر جلب ملخِّص | مقالات Anthropic الهندسية، الإعلان وسجل التغييرات، مقال النصائح، مقال الجلسات، مقال دورة التطوير، دورة Academy، وصفحات hooks (المرجع) و permission-modes و sub-agents و skills و model-config. اقتباساتها قريبة من الحرفي لا مضمونة | افتح الصفحة قبل الاعتماد على نص حرفي منها |
| صفحات قُرئت جزئيًا | مرجع hooks (الثلث الأول)، مرجع الإعدادات (الخُمس الأول)، permission-modes. قيم مفاتيح مثل `language` و `attribution` و `sandbox.*` غير محققة | راجع المرجع قبل استخدام مفتاح لم يرد في مثال رسمي |
| أرقام الإعلان | قياس Anthropic لنفسها، مستخرَجة بأداة ملخِّصة. شهادات المجرّبين وبعض التحفظات ظهرت في استخراج واحد من اثنين فلم تُدرج هنا. بطاقة النظام لم تُقرأ | لا تبنِ قرارًا على فرق نقاط |
| المرجع المضمَّن (`model-migration.md` و `prompt-audit.md`) | ملفات Anthropic محلية ضمن Claude Code 2.1.354 بلا رابط عام. ما نُسب إليها وحدها موسوم في المتن | اقرأها في نسختك |
| حصص الاشتراك وعمر الـ cache | لا أرقام منشورة لحصة Opus 5.6 في كل خطة ولا لوزن Fable. عمر الـ cache «نحو ساعة على الاشتراك» من مقال منقول، وصفحة prompt-caching لم تُقرأ | `/usage` على حسابك |
| مسودة الـ hook بـ PowerShell | من صياغة الباحثين ولم تُجرَّب. سلوك الـ hooks داخل تطبيق سطح المكتب على Windows لم يُفحص | اختبرها على ملف محمي قبل الاعتماد عليها |
| ممارسات 2025 التاريخية | وصفة TDD المفصّلة وسلّم كلمات التفكير وقسم «استكشف، خطّط، نفّذ» لم يُعَد التحقق منها؛ الرابط القديم يحوّل إلى صفحة لا تحويها | عاملها تاريخًا |
| تغييرات قريبة | من 16 شباط 2027 «قد تحل طلبات الإذن محل مراجعة المصنِّف» في بعض الجلسات، ونطاقه لمشتركي الخطط لم يُقرأ. الوضع السريع لـ Opus 5.6 «قريبًا» بلا تاريخ. سجل التغييرات الأخير لم يُراجَع | أعد قراءة صفحتي permission-modes و fast-mode في شباط |
| أسس قواعد النطاق | نص IAS 21 لم يُقتبس؛ آليات فرض الإلحاق فقط في قاعدة بعينها، والتحقق من صيغة IMEI، وحدود يوم العمل الزمنية بلا مصدر؛ أرقام CLDR الافتراضية لكل بلد عربي لم تُتحقق | تُحسم في ADR كل منها بعد اختيار التقنية |
| الأدلة من طرف ثالث | مراجعة Böckeler (تشرين الأول 2025) تسبق جيل 2026؛ دراسة ETH قُرئ ملخصها فقط؛ دراسة DAPLab نوعية وعلى نماذج أقدم؛ لا مقارنة منشورة بين Spec Kit و Kiro و BMAD وإعداد أخف | عاملها اتجاهًا لا حكمًا |
| ما لم يُبحث أصلًا | توفر اشتراك Claude و GitHub وطرق الدفع من مكان عمل المطوّر؛ إمكانية شراء خطة Team لمستخدم واحد؛ إضافات ذكاء الشيفرة للتقنية التي ستُختار | يُسأل عنه قبل الالتزام بسير عمل يعتمد عليه |

## الخلاصة

أثقل قرار جودة في «محلّي» لم يُتخذ بعد، وهو اختيار التقنية. كل ما في هذا التقرير يفترض أن Claude يستطيع تشغيل فحص ورؤية نتيجته، والإرشاد المنشور يصمت تمامًا حيث يحتاجه المشروع أكثر: واجهة أصلية على Android و Windows. تقنية تعطي Claude عينين على الشاشة العربية تجعل مئات الشاشات عملًا يتحقق من نفسه؛ وتقنية لا تعطيه ذلك تجعلك أنت مجموعة الاختبارات. لذلك تبدأ الخطة بجلسات قرار تختبر هذا السؤال بالتجربة، قبل أي سطر من المنتج.

والدرس الثاني أن هذا الدليل نفسه مكتوب لنموذج بعينه. Anthropic أسقطت في عامين إعادة ضبط السياق والدورات المصغّرة والحروف الكبيرة وكلمات التفكير، وستُسقط غيرها. فمع كل ترقية نموذج شغّل `/doctor prompt-audit`، وجرّب حذف مكوّن واحد من سير عملك وأبقِه محذوفًا إن لم تسؤ النتائج. ما لا يتقادم هو ما لا يعتمد على حكم النموذج: الاختبارات، والـ hooks القليلة، وحماية الفرع، وتوقيعك. ولأن أندر مواردك كمطوّر منفرد هو انتباه المراجعة، أنفقه حيث لا يُعوَّض الخطأ: المال، والمزامنة، والترحيلات. الباقي يكفيه دليل مقروء وفحص أخضر.
