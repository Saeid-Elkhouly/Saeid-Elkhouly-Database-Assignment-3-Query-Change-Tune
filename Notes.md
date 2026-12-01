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

