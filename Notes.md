#Task6
انا متوقع ان يظهر عندي تلاته operaters اساسين هما => Clustered index , Sort, Select واتوقع اعتقد operators كمان بس مش عارف اساميهم دول الحاجات الي ظهرت في شرح البشمهندس 


![plan](screenshots/task06/06_props_sort.png)
بالنسبة للـ Actual Execution Mode وEstimated Execution Mode، الاتنين عندي قيمتهم Row، وده معناه إن SQL Server كان متوقع إن الـ Sort يشتغل بنظام Row Mode، وده بالفعل اللي حصل وقت التنفيذ. والفرق بين الـ Estimated والـ Actual إن الأول بيوضح SQL Server كان متوقع إيه قبل التنفيذ، والتاني بيوضح إيه اللي حصل فعلًا.

بالنسبة للـ Actual Number of Rows for All Executions، قيمتها 15، وده معناه إن الـ Sort تعامل فعليًا مع 15 Row. أما الـ Estimated Number of Rows for All Executions فقيمتها برضه 15، وده معناه إن SQL Server كان متوقع من البداية إن الـ Sort يتعامل مع 15 Row، وبالتالي التوقع هنا كان مطابق للي حصل فعلًا.

وعندنا كمان Estimated Number of Rows Per Execution وقيمتها 15، ودي بتوضح عدد الـ Rows المتوقع إن الـ Sort يتعامل معاها في كل مرة بيتنفذ فيها. وبما إن Estimated Number of Executions قيمتها 1، فده معناه إن SQL Server كان متوقع إن الـ Sort يتنفذ مرة واحدة. وده فعلًا اللي حصل، لأن Number of Executions قيمتها برضه 1.


## Index Seek

![plan](screenshots/task06/06_props_index_seek.png)

بالنسبة للـ Index Seek، ده معناه إن SQL Server استخدم الـ Index عشان يوصل للبيانات المطلوبة بدل ما يعمل Scan على كل البيانات. وده بيساعده إنه يوصل للـ Rows اللي محتاجها بشكل مباشر بناءً على شروط البحث. ومن خلال الـ Object أقدر أعرف اسم الـ Index أو الجدول اللي بيتم البحث فيه.

## Compute Scalar

![plan](screenshots/task06/06_props_compute_scalar.png)

الـ Compute Scalar مسؤول عن حساب Expressions أو قيم جديدة أثناء تنفيذ الـ Query. وده موجود عندي بسبب العملية الحسابية `TotalAmount - PaidAmount` اللي بستخدمها لحساب الـ Remaining. يعني SQL Server بيحسب القيمة دي عشان يقدر يستخدمها في النتيجة وفي عملية الترتيب.

## Nested Loops

![plan](screenshots/task06/06_props_nested_loops.png)

الـ Nested Loops هو نوع من أنواع الـ JOIN، وبيستخدمه SQL Server عشان يربط البيانات من جدولين. فكرته إنه بياخد Row من أول Input، وبعد كده يبحث عن الـ Rows المطابقة ليها في الـ Input التاني. وده مرتبط بالـ INNER JOIN الموجود عندي بين Invoices وStudentProfiles، باستخدام الشرط `i.StudentId = sp.Id`.

## Top

![plan](screenshots/task06/06_props_top.png)

الـ Top مسؤول عن تحديد عدد الـ Rows اللي ترجع من الـ Query، وده بسبب استخدام `TOP (15)` عندي. يعني أنا طالب من SQL Server يرجع أول 15 Row بس من النتيجة. لكن ده مش معناه بالضرورة إنه هيقرأ 15 Row بس، لأن عندي ORDER BY، فلازم يحدد الصفوف المطلوبة بعد الترتيب.

## SELECT

![plan](screenshots/task06/06_props_select.png)

الـ SELECT اللي ظاهر في أعلى الـ Execution Plan بيمثل الـ Query نفسها، وبيوضح الـ Statement اللي أنا نفذتها. يعني هو بيمثل المستوى النهائي للـ Query، بعد تنفيذ باقي الـ Operators المسؤولة عن الوصول للبيانات والـ JOIN والحساب والترتيب.


#Task7
انا اعتقد ان التاسك كلو بيلعب علي حتة ان ال query تبقا saragable زي ما ااحنا خدنا في المحاضره الي هو اثبات حتي مع وجود ال index مش هيحصل
index seek بالعكس هيحصل index scan الي هو هيمشي او هيقرأ page page 
لما بحثت لقيت ان دول بيخلوا ال query non-saragable

Sargable vs. Non-Sargable Examples

• Functions on indexed columns:
	• Non-sargable: WHERE YEAR(order_date) = 2025 (wraps the column in a function)
	• Sargable: WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01' (keeps the column raw for a range seek)
• Math or transformations on columns:
	• Non-sargable: WHERE price + 10 > 100
	• Sargable: WHERE price > 90
• Wildcards in LIKE:
	• Non-sargable: WHERE city LIKE '%Cairo' (leading wildcard prevents seeking)
	• Sargable: WHERE city LIKE 'Cairo%' (trailing wildcard can use an ordered index)

##7.1

before:
(1054 rows affected)
Table 'Users'. Scan count 1, logical reads 1006, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.

After:

(1054 rows affected)
Table 'Users'. Scan count 1, logical reads 13, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.

##7.2

before:
 logical reads 599

 after:
 logical reads 3,

 ##7.3
 before:
  logical reads 1267
after:
logical reads 20

 ##7.4
 before:
 محصلش رن اصلا حصل بيغيب كتير اوي بيحصل زي freeze كدا
after:
 logical reads 4,

 ##7.5
 هنا مفيش فرق حصل في ال logical reads الاتنين طلعوا بصفر لكن الفرث في ان ال ال after استخدم seek او ال index يعني السبب 
 بحثت عنه قال ان بيحصل implicit conversion بين ال nvarchar وال varchar
 بس اظن لان الداتا الي موجوده مفيش  حاجه بت match 

 ##7.6
 نفس 7.5

 ##7.7
 before:
  logical reads 1267 .Problem: وجود OR بين فحص الـ Parameter والمقارنة بالعمود بيخلي SQL Server محتاج يتعامل مع حالتين مختلفتين باستخدام نفس الـ Query، وده ممكن ينتج عنه Execution Plan مش مناسب للقيمة الحالية.
دا التفسير الي لقيتته
  after:
  logical reads 18 
  Why: OPTION (RECOMPILE) بيخلي SQL Server يعيد بناء الـ Execution Plan بناءً على قيمة الـ Parameter الحالية بدل إعادة استخدام Plan محفوظ

  ##7.8
  before:
   logical reads 3
after:
 logical reads 3 
 انا بصيت علي الاتنين لقيتهم الاتين مستخدمين ال index



 TAsk8
 في الأول أنا سألت ChatGPT إزاي أقدر أعمل مثال فعلي يحصل فيه Spill to TempDB، فقال لي إننا محتاجين الأول نستكشف الداتابيز ونعرف أكبر Tables عندي من ناحية عدد الـ Rows، علشان نختار Table فيها Data كتير وتكون مرشحة إن يحصل فيها Sort Spill.
فاداني أول Query علشان أجيب عدد الـ Rows في كل Table وأرتبهم من الأكبر للأصغر. ولما شغلتها لقيت إن أكبر Table عندي هي operations.AuditLogs، وعدد الـ Rows فيها حوالي 12 مليون Row. فاقترح عليّا نستخدم الجدول ده، لأنه أكبر Table عندي وبالتالي احتمال ظهور المشكلة فيه أكبر، خصوصاً لما نعمل Sorting على عدد كبير من البيانات.
بعد كده فهمت إن الـ Memory Grant دي عبارة عن مساحة في الـ RAM بيخصصها SQL Server للـ Query أثناء التنفيذ، ودي بتكون مهمة لبعض الـ Operators اللي بتحتاج مساحة تشتغل فيها، زي الـ Sort والـ Hash Match. لكن مش كل الـ Operators بتحتاج Memory Grant، وكمان مش معنى إن عندي أكتر من Operator محتاج Memory إن كل واحد فيهم بياخد Grant منفصلة، لأن الـ Memory Grant بتكون على مستوى الـ Query نفسها، والـ Operators اللي محتاجاها بيستخدموا المساحة دي حسب احتياجهم.
يعني مثلاً الـ Sort محتاج مساحة يجهز فيها البيانات ويرتبها قبل ما يطلعها بالترتيب المطلوب. وعلشان SQL Server يحدد المساحة اللي هيحتاجها، هو بيعمل Estimate لعدد الـ Rows وحجم البيانات المتوقع، وعلى أساس التقديرات دي بيحدد الـ Memory Grant المناسبة.
المشكلة بقى بتحصل لما الـ Estimated Rows تكون أقل بكتير من الـ Actual Rows، يعني هو كان متوقع إنه هيتعامل مع عدد معين من الـ Rows، لكن أثناء التنفيذ يكتشف إن العدد الفعلي أكبر بكتير من اللي كان متوقعه. ساعتها ممكن الـ Memory Grant اللي اتخصصتله متكونش كفاية إنه يحتفظ بكل البيانات اللي محتاج يرتبها في الـ Memory.
هنا بيحصل حاجة اسمها Spill to TempDB، ودي معناها إن SQL Server بدل ما يحتفظ بكل البيانات في الـ Memory، بيبدأ يكتب أجزاء من البيانات اللي بيشتغل عليها في الـ TempDB كبيانات مؤقتة، وبعد كده يرجع يقرا الأجزاء دي تاني ويكمل عملية الترتيب والدمج بينها لحد ما يخلص. وده طبعاً بيخلي التنفيذ أبطأ، لأنه بقى فيه عمليات كتابة وقراءة إضافية على الـ TempDB بدل ما العملية كلها تتم في الـ Memory.
أنا كمان فهمت إن الـ Spill مش معناه إن SQL Server بيطلب Memory Grant جديدة بعد ما المساحة تخلص، لكن هو بيستخدم الـ TempDB كمساحة مؤقتة تساعده يكمل العملية بالذاكرة المتاحة.
أنا جربت أطبق الكلام ده على جدول operations.AuditLogs، والجدول ده فيه عدد كبير من الـ Rows. أول Query شغلتها ظهر فيها Clustered Index Scan وHash Match وSort، ولما فتحت Properties بتاعة الـ SELECT لقيت إن الـ Memory Grant حوالي 1064 KB، لكن ملقيتش أي Warning على الـ Sort أو الـ Hash Match يدل على إن حصل Spill to TempDB.
بعد كده جربت Query تانية وقللت فيها الـ Memory Grant باستخدام MAX_GRANT_PERCENT، ودي أخدت حوالي أربع دقايق في التنفيذ، لكن برضه مظهرش أي Warning يدل على حدوث Spill.
فأنا فاهم الفكرة النظرية بتاعة الـ Memory Grant والـ Spill، لكن اللي لسه مش واضح بالنسبالي هو إزاي أقدر أعمل مثال فعلي يظهر فيه الـ Spill Warning في الـ Actual Execution Plan، وإزاي أحدد الـ Spill Level وأفهم معناه. لأن مجرد إن الـ Query تكون بطيئة أو إن الـ Memory Grant تكون صغيرة مش كفاية علشان أقول إن حصل Spill، ولازم أشوف دليل واضح في الـ Execution Plan.



Task9
- Hash Match (Aggregate) بيستخدم Hash Table علشان يجمع القيم المتشابهة ويحتفظ بنسخة واحدة من كل قيمة. مش محتاج إن البيانات تكون مترتبة قبلها.
- Stream Aggregate بيقرأ البيانات وهي مترتبة، وكل ما يلاقي قيمة مختلفة يبدأ مجموعة جديدة. علشان كده مش محتاج يبني Hash Table، لكنه محتاج الـ input يكون مرتب حسب العمود أو الأعمدة اللي بنعمل عليها DISTINCT.
يعني لو عندنا Index مناسب يبدأ بـ ActionCode، ممكن SQL Server يستفيد من ترتيب الـ Index ويستخدم Stream Aggregate بدل ما يحتاج Hash Aggregate أو Sort إضافي. لكن لازم الخطة الفعلية تأكد لنا إيه اللي حصل.


Task10

بالنسبة لاستخدام Numbers أو GUIDs كـ IDs، فكل واحد ليه مميزات وعيوب، والاختيار بيعتمد على طبيعة السيستم.
الـ Numbers زي INT أو BIGINT بتكون مناسبة لما الـ IDs بتتولد من نفس Database، لأنها أصغر في الحجم، وبتاخد مساحة أقل في الـ Storage والـ Indexes، وكمان غالباً بتكون أفضل في الأداء مع الـ JOIN والـ Index Seek. لكن لو عندي أكتر من Database أو أكتر من Server بيولد IDs، ممكن يحصل تعارض لو كل واحد بيولد نفس الأرقام، إلا لو عملنا نظام لتوزيع الأرقام.
أما الـ GUID فهو Unique تقريباً على مستوى الأنظمة المختلفة، وده بيخليه مناسب لو عندي أكتر من Server أو Database بيولدوا Records بشكل مستقل، أو لو محتاج أجهز الـ ID قبل ما أتصل بالـ Database. لكن حجمه أكبر من INT وBIGINT، وده بيزود مساحة التخزين وحجم الـ Indexes، وممكن يأثر على أداء الـ Indexes خصوصاً لو استخدمت GUID عشوائي كـ Clustered Key بسبب الـ Page Splits والـ Fragmentation.
فبشكل عام، لو السيستم عنده Database واحدة والـ IDs بتتولد منها، غالباً INT أو BIGINT اختيار مناسب. أما لو السيستم Distributed وفيه أكتر من مصدر بيولد البيانات بشكل مستقل، فالـ GUID ممكن يكون أنسب، مع مراعاة تأثير حجمه وطريقة توليده على الـ Indexes.