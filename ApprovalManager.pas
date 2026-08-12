// هذه الوحدة تمثل واجهة برنامج المدير في نظام الموافقة على الطلبات عبر البريد الإلكتروني.
unit ApprovalManager;

// بداية قسم الواجهة: هنا نعرّف ما سيكون متاحًا للوحدات الأخرى قبل تنفيذ الكود.
interface

// نستعمل الوحدات والمكونات التي يحتاجها هذا الفورم للعمل مع واجهة Delphi والبريد وقاعدة البيانات وبيانات JSON.
uses
// وحدات Windows و Delphi الأساسية ومكونات VCL الخاصة بالواجهة.
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
// SMTP مسؤول عن إرسال البريد، و IMAP عن استقبال وقراءة البريد، و ManagerDB عن قاعدة بيانات المدير، و JSON عن تحويل البيانات.
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,SMTP,IMAP, ManagerDB,JSON;
// بداية تعريف الأنواع والكلاسات.

type
// تعريف الفورم الرئيسي للمدير، وهو فورم من نوع TForm.
  TManager = class(TForm)
// Label1 هو عنصر نصي موجود على واجهة البرنامج.
    Label1: TLabel;
// Label2 يعرض رقم الطلب الحالي.
    Label2: TLabel;
// Label3 هو عنصر نصي موجود على الواجهة.
    Label3: TLabel;
// Label4 يعرض اسم الموظف صاحب الطلب.
    Label4: TLabel;
// Label5 هو عنصر نصي موجود على الواجهة.
    Label5: TLabel;
// Label6 يعرض المهمة المطلوبة.
    Label6: TLabel;
// Label7 هو عنصر نصي موجود على الواجهة.
    Label7: TLabel;
// Label8 يعرض حالة الطلب مثل Pending أو Approved أو Rejected.
    Label8: TLabel;
// Label9 هو عنصر نصي موجود على الواجهة.
    Label9: TLabel;
// Panel1 يمثل لوحة لتجميع وترتيب عناصر الواجهة.
    Panel1: TPanel;
// Button1 هو الزر المرتبط بعملية الموافقة على الطلب.
    Button1: TButton;
// Button2 هو الزر المرتبط بعملية رفض الطلب.
    Button2: TButton;
// Button3 موجود على الواجهة حسب تصميم الفورم.
    Button3: TButton;
// Button4 يستعمل للتنقل إلى الطلب السابق.
    Button4: TButton;
// Button5 يستعمل للتنقل إلى الطلب التالي.
    Button5: TButton;
// Memo1 يعرض وصف الطلب.
    Memo1: TMemo;
// Timer1 يستعمل لفحص البريد بشكل دوري دون أن يضطر المدير إلى الضغط على زر يدويًا.
    Timer1: TTimer;
// Label10 هو عنصر نصي موجود على الواجهة.
    Label10: TLabel;
// DATRES يعرض تاريخ إنشاء الطلب.
    DATRES: TLabel;
// Label12 هو عنصر نصي موجود على الواجهة.
    Label12: TLabel;
// Label13 هو عنصر نصي موجود على الواجهة.
    Label13: TLabel;
// هذا الإجراء ينفذ تلقائيًا عند انتهاء الفترة المحددة للـ Timer.
    procedure Timer1Timer(Sender: TObject);
// تعريف الإجراء الذي يفحص البريد الإلكتروني بحثًا عن طلبات جديدة.
    procedure CheckMail;
// ينفذ عند تدمير الفورم لتحرير الموارد.
    procedure FormDestroy(Sender: TObject);
// ينفذ عند الضغط على زر الموافقة.
    procedure Button1Click(Sender: TObject);
// ينفذ عند الضغط على زر الرفض.
    procedure Button2Click(Sender: TObject);
// ينفذ عند الضغط على زر التنقل السابق.
    procedure Button4Click(Sender: TObject);
// ينفذ عند الضغط على زر التنقل التالي.
    procedure Button5Click(Sender: TObject);
// ينفذ عند إغلاق الفورم.
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
// ينفذ عند إظهار الفورم.
    procedure FormShow(Sender: TObject);

// بداية القسم الخاص بالأعضاء الداخلية للكلاس.
  private
    { Déclarations privées }
    private

// كائن IMAP الذي يسمح للمدير بالاتصال بصندوق Gmail وقراءة الرسائل.
  FIMAP: TIMAPMail;
// كائن SMTP الذي يسمح للمدير بإرسال رسائل البريد الإلكتروني.
  FSMTP: TSMTPMail;
// كائن مسؤول عن التعامل مع قاعدة بيانات المدير.
  FDB: TManagerDB;

// يحتفظ برقم السجل الحالي الذي يتم عرضه في الواجهة.
  FCurrentRequest: Integer;

// إجراء مسؤول عن أخذ الطلب الحالي من قاعدة البيانات وعرضه على الواجهة.
  procedure ShowCurrentRequest;

// بداية القسم العام للكلاس.
  public
    { Déclarations publiques }
  end;

var
// المتغير العام الذي يمثل نسخة فورم المدير.
  Manager: TManager;

// بداية قسم تنفيذ الإجراءات والدوال.
implementation

// ربط ملف التصميم DFM الخاص بالفورم مع هذه الوحدة.
{$R *.dfm}

// وحدات إضافية يحتاجها الفورم، ومنها Data للوصول إلى الاتصال بقاعدة البيانات.
  uses Data, How_Are_You;


// بداية الإجراء الذي يعرض الطلب الحالي في واجهة المدير.
  procedure TManager.ShowCurrentRequest;
var
// متغير سيحمل عدد الطلبات الموجودة في نتيجة الاستعلام.
  TotalRequests: Integer;
begin

// إذا كان الاستعلام غير نشط فلا توجد بيانات يمكن عرضها، لذلك نخرج من الإجراء.
  if not FDB.Query.Active then
    Exit;

// الحصول على عدد السجلات الموجودة في الاستعلام.
  TotalRequests := FDB.Query.RecordCount;

// التحقق هل توجد طلبات أصلًا.
  if TotalRequests = 0 then
  begin
// إذا لم توجد طلبات، نعرض الرقم صفر.
    Label2.Caption := '0';
// تفريغ مكان اسم الموظف.
    Label4.Caption := '';
// تفريغ مكان المهمة.
    Label6.Caption := '';
// إظهار رسالة تفيد بأنه لا توجد طلبات.
    Label8.Caption := 'No Requests';
// مسح وصف الطلب من Memo.
    Memo1.Clear;
    Exit;
  end;

// حماية المؤشر من أن يصبح أقل من أول سجل.
  if FCurrentRequest < 0 then
    FCurrentRequest := 0;

// حماية المؤشر من تجاوز آخر سجل موجود.
  if FCurrentRequest >= TotalRequests then
    FCurrentRequest := TotalRequests - 1;

// RecNo يبدأ من 1، لذلك نضيف 1 إلى المؤشر الداخلي الذي يبدأ من 0.
  FDB.Query.RecNo := FCurrentRequest + 1;

// عرض المعرف الفريد للطلب الحالي.
  Label2.Caption :=
   FDB.Query.FieldByName('RequestGUID').AsString;

// قراءة اسم الموظف من الحقل EmployeeName وعرضه.
  Label4.Caption :=
    FDB.Query.FieldByName('EmployeeName').AsString;

// قراءة المهمة من قاعدة البيانات وعرضها.
  Label6.Caption :=
    FDB.Query.FieldByName('Mission').AsString;

// قراءة حالة الطلب وعرضها في الواجهة.
  Label8.Caption :=
    FDB.Query.FieldByName('Status').AsString;

// قراءة وصف الطلب ووضعه داخل Memo.
  Memo1.Lines.Text :=
    FDB.Query.FieldByName('Description').AsString;

// عرض تاريخ إنشاء الطلب.
  DATRES.Caption:=
    FDB.Query.FieldByName('DateRequest').AsString;

// عرض تاريخ اتخاذ القرار من المدير.
  label12.Caption:=
    FDB.Query.FieldByName('DecisionDate').AsString;
end;

// بداية إجراء الموافقة على الطلب.
procedure TManager.Button1Click(Sender: TObject);
var
// متغير يحمل البيانات التي سيتم إرسالها للموظف كنتيجة للقرار.
  ResultData: TResultData;
// النص النهائي بصيغة JSON الذي سيتم وضعه داخل البريد.
  JSONText: String;
// متغير يحمل المعرف الفريد للطلب.
  GUID: String;
// متغير يحمل البريد الإلكتروني للموظف صاحب الطلب.
  EmployeeEmail: String;
begin

// التأكد من أن الاستعلام متصل ونشط قبل التعامل مع البيانات.
  if not FDB.Query.Active then
    Exit;

// التأكد من وجود سجل طلب حالي.
  if FDB.Query.IsEmpty then
  begin
// إذا لم يوجد أي طلب، نعرض رسالة ونخرج.
    ShowMessage('لا يوجد طلب');
    Exit;
  end;

// استخراج المعرف الفريد للطلب الحالي من قاعدة البيانات.
  GUID :=
    FDB.Query.FieldByName('RequestGUID').AsString;

// استخراج بريد الموظف الذي سيرسل إليه المدير نتيجة القرار.
  EmployeeEmail :=
    FDB.Query.FieldByName('EmployeeEmail').AsString;

// إنشاء كائن نتيجة القرار الذي سيتم تحويله إلى JSON.
  // إنشاء نتيجة القرار
// تحديد نوع الرسالة على أنها RESULT حتى يعرف الموظف أن هذه رسالة نتيجة.
  ResultData.RequestType :=
    'RESULT';

// ربط النتيجة بنفس معرف الطلب الذي أرسله الموظف.
  ResultData.RequestGUID :=
    GUID;

// تحديد القرار على أنه موافقة.
  ResultData.Status :=
    'Approved';

// وضع التعليق الذي سيصل إلى الموظف مع النتيجة.
  ResultData.Comment :=
    'تمت الموافقة على الطلب';

// تسجيل تاريخ ووقت اتخاذ القرار.
  ResultData.DecisionDate :=
    DateTimeToStr(Now);

// تحويل بيانات نتيجة القرار من سجل Delphi إلى نص JSON.
  // تحويل النتيجة إلى JSON
  JSONText :=
    TJSONHelper.ResultToJSON(
      ResultData
    );

// إرسال رسالة النتيجة إلى الموظف عبر SMTP.
  // إرسال النتيجة إلى الموظف
// استدعاء دالة إرسال البريد باستخدام خادم Gmail والمنفذ وحساب الإرسال.
  if FSMTP.SendMail(
    'smtp.gmail.com',
    587,

    'djallel@gmail.com',

    'xfml qxzz jvxi yukk',

    'djallel@gmail.com',

    EmployeeEmail,

    'RESULT',

    JSONText

  ) then
  begin

// بعد نجاح إرسال البريد، نحدّث حالة الطلب في قاعدة بيانات المدير.
    // تحديث حالة الطلب في قاعدة بيانات المدير
    if FDB.UpdateStatus(
      GUID,
      'Approved',
      ResultData.Comment,
      ResultData.DecisionDate
    ) then
    begin

// إعادة تحميل الطلبات حتى تظهر الحالة الجديدة في الاستعلام.
      FDB.OpenRequests;

// تحديث عناصر الواجهة لعرض البيانات الجديدة.
      ShowCurrentRequest;

// إخبار المدير بأن الموافقة أرسلت وتم تحديث الطلب.
      ShowMessage(
        'تمت الموافقة وإرسال النتيجة للموظف'
      );

    end
    else
    begin
// البريد أُرسل، لكن تحديث قاعدة البيانات فشل.
      ShowMessage(
        'تم إرسال البريد، لكن فشل تحديث قاعدة البيانات'
      );
    end;

  end
  else
  begin

// إذا فشل SMTP في الإرسال، نعرض رسالة الخطأ.
    ShowMessage(
      'فشل إرسال نتيجة الموافقة'
    );

  end;

end;

// بداية إجراء رفض الطلب.
procedure TManager.Button2Click(Sender: TObject);
var
// متغير يحمل بيانات نتيجة الرفض.
  ResultData: TResultData;
// النص الذي سيحمل بيانات النتيجة بصيغة JSON.
  JSONText: String;
// المعرف الفريد للطلب.
  GUID: String;
// بريد الموظف الذي سيستقبل نتيجة الرفض.
  EmployeeEmail: String;
begin

// التأكد من أن الاستعلام نشط.
  if not FDB.Query.Active then
    Exit;

// التأكد من وجود طلب يمكن رفضه.
  if FDB.Query.IsEmpty then
  begin
// لا يوجد طلب حالي، لذلك لا يمكن تنفيذ الرفض.
    ShowMessage('لا يوجد طلب');
    Exit;
  end;

// الحصول على معرف الطلب الحالي.
  GUID :=
    FDB.Query.FieldByName('RequestGUID').AsString;

// الحصول على بريد الموظف.
  EmployeeEmail :=
    FDB.Query.FieldByName('EmployeeEmail').AsString;

// تحديد نوع الرسالة على أنها نتيجة قرار.
  ResultData.RequestType :=
    'RESULT';

// ربط نتيجة الرفض بنفس الطلب.
  ResultData.RequestGUID :=
    GUID;

// تحديد حالة الطلب على أنها Rejected.
  ResultData.Status :=
    'Rejected';

// كتابة التعليق الذي سيظهر للموظف.
  ResultData.Comment :=
    'تم رفض الطلب';

// تسجيل تاريخ ووقت الرفض.
  ResultData.DecisionDate :=
    DateTimeToStr(Now);

// تحويل بيانات الرفض إلى JSON قبل إرسالها بالبريد.
  JSONText :=
    TJSONHelper.ResultToJSON(
      ResultData
    );

// إرسال نتيجة الرفض إلى الموظف.
  if FSMTP.SendMail(
    'smtp.gmail.com',
    587,

    'djallel@gmail.com',

    'cxvl qgzw jtxi yauk',

    'djallel@gmail.com',

    EmployeeEmail,

    'RESULT',

    JSONText

  ) then
  begin

// بعد نجاح الإرسال، تحديث حالة الطلب في قاعدة بيانات المدير.
    if FDB.UpdateStatus(
      GUID,
      'Rejected',
      ResultData.Comment,
      ResultData.DecisionDate
    ) then
    begin

// إعادة تحميل بيانات الطلبات.
      FDB.OpenRequests;

// إعادة عرض الطلب الحالي بعد تحديث حالته.
      ShowCurrentRequest;

// إظهار رسالة نجاح عملية الرفض.
      ShowMessage(
        'تم رفض الطلب وإرسال النتيجة للموظف'
      );

    end
    else
    begin

// البريد أرسل، لكن قاعدة البيانات لم تتحدث.
      ShowMessage(
        'تم إرسال البريد، لكن فشل تحديث قاعدة البيانات'
      );

    end;

  end
  else
  begin

// فشل إرسال نتيجة الرفض عبر البريد.
    ShowMessage(
      'فشل إرسال نتيجة الرفض'
    );

  end;

end;

// بداية إجراء الانتقال إلى الطلب السابق.
procedure TManager.Button4Click(Sender: TObject);
begin

// إنقاص رقم السجل الحالي بمقدار واحد.
  Dec(FCurrentRequest);

// عرض الطلب الذي أصبح حاليًا.
  ShowCurrentRequest;

end;

// بداية إجراء الانتقال إلى الطلب التالي.
procedure TManager.Button5Click(Sender: TObject);
begin

// زيادة رقم السجل الحالي بمقدار واحد.
  Inc(FCurrentRequest);

// عرض الطلب الجديد.
  ShowCurrentRequest;

end;

// بداية الإجراء المسؤول عن فحص البريد الوارد.
procedure TManager.CheckMail;
var
// سيحمل عنوان البريد المرسل.
  FromMail: String;
// سيحمل عنوان الرسالة.
  Subject: String;
// سيحمل محتوى الرسالة.
  Body: String;

// متغير سيحمل بيانات الطلب بعد تحويل JSON إليها.
  Request: TRequestData;

// مصفوفة تحتوي على أرقام الرسائل غير المقروءة.
  MailIndexes: TArray<Integer>;

// عداد المرور على الرسائل.
  I: Integer;
// رقم الرسالة الحالية داخل صندوق البريد.
  MailIndex: Integer;

// متغير يحدد هل تم حفظ الطلب في قاعدة البيانات بنجاح.
  Inserted: Boolean;

begin

// الاتصال بخادم IMAP الخاص بـ Gmail حتى نتمكن من قراءة البريد.
  // الاتصال بـ IMAP
// استخدام خادم IMAP الخاص بـ Gmail.
  if not FIMAP.Connect(
// المنفذ 993 مخصص لاتصال IMAP الآمن.
    'imap.gmail.com',
    993,
// حساب Gmail الذي سيتم فحص صندوقه.
    'djallel@gmail.com',
// كلمة مرور التطبيق المستخدمة للاتصال بالحساب.
    'cemh qjxz jrxi ywuc'
  ) then
    Exit;

  try

// طلب قائمة الرسائل غير المقروءة فقط لتجنب معالجة كل الرسائل في كل مرة.
    // جلب الرسائل غير المقروءة فقط
    MailIndexes :=
      FIMAP.GetUnreadMailIndexes;

// إذا لم توجد رسائل غير مقروءة، فلا يوجد شيء جديد لمعالجته.
    // لا توجد رسائل جديدة
    if Length(MailIndexes) = 0 then
      Exit;

// المرور على كل رسالة غير مقروءة تم العثور عليها.
    // المرور على جميع الرسائل غير المقروءة
    for I :=
      0 to
      High(MailIndexes) do
    begin

// الحصول على رقم الرسالة من المصفوفة.
      MailIndex :=
        MailIndexes[I];

// تهيئة عنوان المرسل قبل قراءة الرسالة.
      FromMail :=
        '';

// تهيئة عنوان الرسالة.
      Subject :=
        '';

// تهيئة محتوى الرسالة.
      Body :=
        '';

// بداية قراءة الرسالة الحالية.
      // =================================================
      // قراءة الرسالة
      // =================================================

// قراءة بيانات الرسالة: المرسل والعنوان والمحتوى.
      if not FIMAP.ReadMail(
        MailIndex,
        FromMail,
        Subject,
        Body
// إذا فشلت قراءة الرسالة ننتقل إلى الرسالة التالية.
      ) then
        Continue;

// هنا نتحقق من نوع الرسالة التي وصلت إلى المدير.
      // =================================================
// المدير يعالج فقط الرسائل التي تحمل العنوان REQUEST.
      // المدير يهتم فقط برسائل REQUEST
      // =================================================

// مقارنة عنوان الرسالة بعد إزالة المسافات الزائدة مع REQUEST.
      if not SameText(
        Trim(Subject),
        'REQUEST'
      ) then
      begin

// إذا لم تكن REQUEST فهي ليست مخصصة للمدير.
        // هذه ليست REQUEST
// غالبًا ستكون هذه رسالة RESULT أرسلها المدير في اتجاه الموظف.
        // غالبا RESULT
        //
// المدير لا يعالج هذه الرسالة.
        // المدير لا يعالجها
// نعيدها إلى حالة غير مقروءة.
        // يجب أن تبقى غير مقروءة
// الهدف أن يستطيع الطرف الآخر قراءتها.
        // لكي يقرأها الموظف

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread(
          MailIndex
        );

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية تحويل محتوى الرسالة من JSON إلى بنية TRequestData.
      // =================================================
// بعد التحويل تصبح البيانات منظمة ويمكن الوصول إلى حقول الطلب.
      // تحويل JSON إلى TRequestData
      // =================================================

// محاولة تحويل النص إلى كائن طلب.
      if not TJSONHelper.JSONToRequest(
        Trim(Body),
        Request
      ) then
      begin

// إذا فشل تحليل JSON فلا نريد فقدان الرسالة.
        // فشل قراءة JSON
// لذلك نعيدها إلى حالة غير مقروءة.
        // نعيد الرسالة إلى غير مقروءة

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread(
          MailIndex
        );

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية التحقق الثاني من نوع الطلب داخل JSON نفسه.
      // =================================================
// حتى لو كان عنوان البريد REQUEST يجب أن يكون RequestType داخل JSON أيضًا REQUEST.
      // التأكد أن RequestType هو REQUEST
      // =================================================

// مقارنة نوع الطلب بالقيمة REQUEST.
      if not SameText(
        Trim(Request.RequestType),
        'REQUEST'
      ) then
      begin

// إذا كانت البيانات لا تمثل طلبًا صحيحًا.
        // ليست رسالة REQUEST صحيحة
// نعيد الرسالة إلى غير مقروءة حتى لا تضيع.
        // نعيدها إلى غير مقروءة

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread(
          MailIndex
        );

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية التحقق من عدم وجود نفس الطلب مسبقًا.
      // =================================================
// نستخدم RequestGUID لأن كل طلب له معرف فريد.
      // التأكد هل الطلب موجود مسبقا
      // =================================================

// البحث في قاعدة بيانات المدير عن الطلب.
      if FDB.RequestExists(
        Request.RequestGUID
      ) then
      begin

// الطلب موجود مسبقًا.
        // الطلب موجود من قبل
        //
// لا نحتاج إلى إدخاله مرة ثانية.
        // لا نحتاج إلى معالجته مرة أخرى
// يمكن ترك الرسالة مقروءة لأنها عولجت سابقًا.
        // يمكن ترك الرسالة مقروءة

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية حفظ الطلب الجديد في قاعدة بيانات المدير.
      // =================================================
// يتم حفظ معلومات الطلب وحالته الأولية Pending.
      // حفظ الطلب في قاعدة بيانات المدير
      // =================================================

// تخزين نتيجة عملية الإدخال في المتغير Inserted.
      Inserted :=
// إدخال الطلب في قاعدة البيانات باستخدام البيانات القادمة من JSON.
        FDB.InsertRequest(
          Request.RequestGUID,
          Request.EmployeeName,
          Request.EmployeeEmail,
          Request.ManagerEmail,
          Request.Mission,
          Request.Description,
          Request.DateRequest,
          'Pending'
        );

// إذا نجح الإدخال.
      if Inserted then
      begin

// تم حفظ REQUEST بنجاح.
        // =================================================
        // نجح حفظ REQUEST
        //
// لذلك تبقى الرسالة مقروءة لأنها عولجت.
        // الرسالة تبقى مقروءة
        // لأنها عولجت بنجاح
        // =================================================

      end
      else
      begin

// إذا فشل حفظ الطلب في قاعدة البيانات.
        // =================================================
        // فشل حفظ الطلب
        //
// نعيد الرسالة إلى غير مقروءة.
        // نعيد الرسالة إلى غير مقروءة
// حتى يستطيع البرنامج محاولة معالجتها مرة أخرى.
        // لكي يحاول المدير معالجتها مرة أخرى
        // =================================================

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread(
          MailIndex
        );

      end;

    end;

// بعد الانتهاء من المرور على الرسائل، نعيد تحميل بيانات قاعدة البيانات مرة واحدة.
    // =====================================================
// هذا أفضل من إعادة تحميلها بعد كل رسالة.
    // إعادة تحميل قاعدة البيانات مرة واحدة
    // =====================================================

// فتح الاستعلام من جديد للحصول على البيانات المحدثة.
    FDB.OpenRequests;

// بداية تحديث عرض الطلبات في الواجهة.
    // =====================================================
// سنعرض الطلبات بعد التحديث.
    // عرض آخر الطلبات
    // =====================================================

// نرجع إلى أول سجل حتى يظهر الطلب الجديد في البداية.
    FCurrentRequest :=
      0;

// تحديث عناصر الواجهة.
    ShowCurrentRequest;

// finally يضمن تنفيذ قطع الاتصال حتى لو حدث خروج من الإجراء.
  finally

// تعليق يوضح أن الخطوة التالية هي قطع الاتصال.
    // قطع الاتصال
// قطع اتصال IMAP بعد الانتهاء من فحص البريد.
    FIMAP.Disconnect;

  end;

end;

// بداية إجراء إغلاق فورم المدير.
procedure TManager.FormClose(Sender: TObject; var Action: TCloseAction);
begin
// إيقاف المؤقت حتى لا يستمر في فحص البريد بعد إغلاق الفورم.
  Timer1.Enabled := false;
// إظهار الفورم الثاني الموجود في البرنامج.
Form2.show;
end;

// بداية إجراء تدمير الفورم وتحرير الكائنات.
procedure TManager.FormDestroy(Sender: TObject);
begin

// تحرير كائن IMAP من الذاكرة.
  FIMAP.Free;

// تحرير كائن SMTP من الذاكرة.
  FSMTP.Free;

// تحرير كائن قاعدة البيانات من الذاكرة.
  FDB.Free;

end;

// بداية إجراء إظهار فورم المدير.
procedure TManager.FormShow(Sender: TObject);
begin

// الاتصال بقاعدة بيانات المدير الموجودة داخل مجلد Data بجانب البرنامج.
      DataModule1.ConnectToDatabase(
    ExtractFilePath(Application.ExeName) +
    '\Data\Manager.db'
  );



// إنشاء كائن IMAP لاستقبال وقراءة البريد.
  FIMAP := TIMAPMail.Create;

// إنشاء كائن SMTP لإرسال البريد.
  FSMTP := TSMTPMail.Create;

// إنشاء كائن قاعدة بيانات المدير وربطه باتصال UniDAC.
  FDB := TManagerDB.Create(
    DataModule1.UniConnection
  );

// التأكد من نجاح الاتصال بقاعدة البيانات.
  if not FDB.Connect then
  begin
// إذا فشل الاتصال نعرض رسالة ونوقف تهيئة البرنامج.
    ShowMessage('فشل الاتصال بقاعدة البيانات');
    Exit;
  end;

// تحميل الطلبات الموجودة في قاعدة البيانات.
  FDB.OpenRequests;

// البدء من أول طلب.
  FCurrentRequest := 0;

// عرض أول طلب على الواجهة.
  ShowCurrentRequest;

// تحديد فترة المؤقت بخمسة آلاف ميلي ثانية، أي خمس ثوانٍ.
  Timer1.Interval := 5000;
// تشغيل المؤقت حتى يبدأ البرنامج بفحص البريد تلقائيًا.
  Timer1.Enabled := True;

end;

// بداية الحدث الذي ينفذه Timer1 كل خمس ثوانٍ.
procedure TManager.Timer1Timer(Sender: TObject);
begin
// استدعاء فحص البريد في كل مرة ينتهي فيها المؤقت.
CheckMail;
end;

// نهاية وحدة ApprovalManager.
end.
