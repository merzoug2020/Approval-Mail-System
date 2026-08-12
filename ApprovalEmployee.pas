// هذه الوحدة تمثل واجهة الموظف في نظام إرسال طلبات الموافقة واستقبال نتائج المدير.
unit ApprovalEmployee;

// بداية قسم الواجهة، وهنا نعرّف ما يمكن استعماله من خارج هذه الوحدة.
interface

// الوحدات والمكونات التي يحتاجها الفورم للعمل مع Delphi والبريد وقاعدة البيانات وبيانات JSON.
uses
// وحدات Windows وDelphi الأساسية ومكونات VCL الخاصة بالواجهة.
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
// SMTP لإرسال الطلب، وIMAP لاستقبال النتيجة، وEmployeeDB للتعامل مع قاعدة بيانات الموظف.
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,JSON,SMTP,IMAP,EmployeeDB;

type
// تعريف فورم الموظف الرئيسي.
  TEmployee = class(TForm)
// Label موجود على واجهة الموظف.
    Label1: TLabel;
// Label موجود على واجهة الموظف.
    Label2: TLabel;
// Label موجود على واجهة الموظف.
    Label3: TLabel;
// Label موجود على واجهة الموظف.
    Label4: TLabel;
// Button1 هو زر إرسال طلب الموافقة.
    Button1: TButton;
// Edit1 يستعمل لإدخال اسم الموظف.
    Edit1: TEdit;
// Edit2 يستعمل لإدخال بريد المدير.
    Edit2: TEdit;
// Edit3 يستعمل لإدخال المهمة المطلوبة.
    Edit3: TEdit;
// Memo1 يستعمل لإدخال وصف الطلب.
    Memo1: TMemo;
// Panel لتجميع عناصر الواجهة.
    Panel1: TPanel;
// Label موجود على الواجهة.
    Label5: TLabel;
// Label موجود على الواجهة.
    Label6: TLabel;
// n_req يعرض معرف الطلب الحالي.
    n_req: TLabel;
// Label موجود على الواجهة.
    Label8: TLabel;
// stat يعرض حالة الطلب.
    stat: TLabel;
// Button2 يستعمل للتنقل إلى الطلب التالي.
    Button2: TButton;
// Button3 يستعمل للتنقل إلى الطلب السابق.
    Button3: TButton;
// Label موجود على الواجهة.
    Label7: TLabel;
// mis يعرض المهمة.
    mis: TLabel;
// Label موجود على الواجهة.
    Label9: TLabel;
// Memo2 يعرض وصف الطلب الحالي من قاعدة البيانات.
    Memo2: TMemo;
// Panel ثانٍ لتنظيم جزء آخر من الواجهة.
    Panel2: TPanel;
// Label موجود على الواجهة.
    Label10: TLabel;
// Label موجود على الواجهة.
    Label11: TLabel;
// datsnd يعرض تاريخ إرسال الطلب.
    datsnd: TLabel;
// datrsv يعرض تاريخ استقبال النتيجة.
    datrsv: TLabel;
// Timer1 يفحص البريد تلقائيًا كل فترة زمنية.
    Timer1: TTimer;
// حدث الضغط على زر إرسال الطلب.
    procedure Button1Click(Sender: TObject);
// حدث تدمير الفورم وتحرير الموارد.
    procedure FormDestroy(Sender: TObject);
// حدث الضغط على زر الانتقال التالي.
    procedure Button2Click(Sender: TObject);
// حدث الضغط على زر الانتقال السابق.
    procedure Button3Click(Sender: TObject);
// حدث إغلاق الفورم.
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
// حدث إظهار الفورم.
    procedure FormShow(Sender: TObject);
// حدث المؤقت الذي يفحص البريد.
    procedure Timer1Timer(Sender: TObject);
// بداية القسم الخاص بالأعضاء الخاصة بالكلاس.
  private
    { Déclarations privées }



// كائن SMTP المسؤول عن إرسال الطلبات عبر Gmail.
  FSMTP: TSMTPMail;
// كائن IMAP المسؤول عن قراءة نتائج المدير من البريد.
  FIMAP: TIMAPMail;
// كائن قاعدة بيانات الموظف.
  FDB: TEmployeeDB;

// مؤشر السجل الحالي الذي يعرضه الموظف.
  FCurrentRequest: Integer;
// المعرف الفريد للطلب الحالي.
  FCurrentGUID: String;

// إجراء يفحص البريد بحثًا عن نتيجة جديدة من المدير.
  procedure CheckResultMail;
// إجراء يعرض الطلب الحالي على الواجهة.
  procedure ShowCurrentRequest;
// إجراء يعيد تحميل آخر طلب حسب المعرف الحالي.
  procedure LoadLastRequest;
// بداية القسم العام للكلاس.
  public
    { Déclarations publiques }
  end;

var
// النسخة العامة من فورم الموظف.
  Employee: TEmployee;

// بداية قسم تنفيذ الكود.
implementation

// ربط ملف التصميم DFM بالفورم.
{$R *.dfm}

// وحدات إضافية يحتاجها هذا الفورم، ومنها Data للاتصال بقاعدة البيانات.
 uses Data, How_Are_You;

// بداية الإجراء المسؤول عن فحص البريد واستقبال نتيجة المدير.
procedure TEmployee.CheckResultMail;
var
// سيحمل بريد المرسل.
  FromMail: String;
// سيحمل عنوان الرسالة.
  Subject: String;
// سيحمل محتوى الرسالة.
  Body: String;

// بنية تحتوي بيانات نتيجة المدير بعد تحويل JSON.
  ResultData: TResultData;

// مصفوفة أرقام الرسائل غير المقروءة.
  MailIndexes: TArray<Integer>;

// عداد المرور على الرسائل.
  I: Integer;
// رقم الرسالة الحالية.
  MailIndex: Integer;

// يحدد هل تم تحديث قاعدة البيانات بنجاح.
  Updated: Boolean;

begin

// الاتصال بخادم Gmail عبر IMAP لقراءة البريد.
  // الاتصال بـ IMAP
// إذا فشل الاتصال فلا نستمر في معالجة الرسائل.
  if not FIMAP.Connect( 'imap.gmail.com', 993,'dmdjallel@gmail.com', 'cvml qjzz jbxi ywuk' ) then Exit;

  try

// جلب أرقام الرسائل غير المقروءة فقط.
    // جلب الرسائل غير المقروءة فقط
    MailIndexes :=  FIMAP.GetUnreadMailIndexes;

// إذا لم توجد رسائل غير مقروءة فلا يوجد شيء جديد.
    // لا توجد رسائل جديدة
    if Length(MailIndexes) = 0 then Exit;

// المرور على جميع الرسائل غير المقروءة.
    // المرور على جميع الرسائل غير المقروءة
    for I := 0 to  High(MailIndexes) do
    begin

// أخذ رقم الرسالة الحالية من المصفوفة.
      MailIndex := MailIndexes[I];

// تهيئة متغير المرسل قبل قراءة الرسالة.
      FromMail := '';

// تهيئة عنوان الرسالة.
      Subject :=  '';

// تهيئة محتوى الرسالة.
      Body :='';

// بداية قراءة بيانات الرسالة.
      // قراءة الرسالة
// قراءة المرسل والعنوان والمحتوى من الرسالة الحالية.
      if not FIMAP.ReadMail( MailIndex,FromMail, Subject,Body) then
        Continue;

// هذا الجزء يحدد نوع الرسائل التي يهتم بها برنامج الموظف.
      // =====================================================
// الموظف ينتظر فقط رسائل RESULT التي يرسلها المدير.
      // الموظف يهتم فقط برسائل RESULT
      // =====================================================

// التحقق من أن عنوان الرسالة هو RESULT.
      if not SameText( Trim(Subject),'RESULT') then
      begin

// الرسالة ليست RESULT.
        // هذه ليست RESULT
// من المحتمل أن تكون REQUEST موجهة للمدير.
        // غالبا REQUEST
        //
// الموظف لا يعالج هذا النوع من الرسائل.
        // الموظف لا يعالجها
// يجب أن تبقى الرسالة غير مقروءة.
        // يجب أن تبقى غير مقروءة
// حتى يستطيع المدير معالجتها من جهته.
        // لكي يقرأها المدير

// إعادة الرسالة إلى حالة غير مقروءة.
        FIMAP.MarkAsUnread( MailIndex);

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية تحويل محتوى البريد من JSON إلى بيانات نتيجة منظمة.
      // =====================================================
// تحويل Body إلى بنية TResultData.
      // تحويل Body إلى TResultData
      // =====================================================

// محاولة تحويل النص إلى TResultData.
      if not TJSONHelper.JSONToResult(Trim(Body),ResultData) then
      begin

// فشل تحليل JSON.
        // فشل قراءة JSON
// نعيد الرسالة إلى غير مقروءة.
        // نعيد الرسالة إلى غير مقروءة
// حتى لا تضيع ويمكن إعادة معالجتها لاحقًا.
        // لكي لا تضيع

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread( MailIndex);

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية التحقق من نوع البيانات داخل JSON.
      // =====================================================
// يجب أن تكون قيمة RequestType هي RESULT.
      // التأكد أن RequestType هو RESULT
      // =====================================================

// مقارنة نوع الطلب مع RESULT.
      if not SameText( Trim(ResultData.RequestType),'RESULT' ) then
      begin

// البيانات لا تمثل نتيجة صحيحة.
        // ليست نتيجة صحيحة
// نعيد الرسالة إلى غير مقروءة.
        // نعيدها إلى غير مقروءة

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread(MailIndex);

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية التحقق من وجود الطلب الأصلي في قاعدة بيانات الموظف.
      // =====================================================
// نستخدم RequestGUID لربط نتيجة المدير بالطلب الذي أرسله الموظف.
      // التأكد أن الطلب موجود في قاعدة بيانات الموظف
      // =====================================================

// البحث عن الطلب باستخدام المعرف الفريد.
      if not FDB.GetRequestByGUID( ResultData.RequestGUID) then
      begin

// الطلب غير موجود في قاعدة البيانات.
        // الطلب غير موجود في قاعدة البيانات
        //
// لا نعتبر الرسالة معالجة.
        // لا نعتبر الرسالة معالجة
// نعيدها إلى غير مقروءة.
        // نعيدها إلى غير مقروءة

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread( MailIndex  );

// الانتقال إلى الرسالة التالية.
        Continue;

      end;

// بداية تحديث حالة الطلب في قاعدة بيانات الموظف.
      // =====================================================
// سيتم تغيير الحالة وإضافة تاريخ القرار.
      // تحديث حالة الطلب
      // =====================================================

// تحديث حالة الطلب باستخدام RequestGUID والحالة وتاريخ القرار.
      Updated := FDB.UpdateStatus( ResultData.RequestGUID, ResultData.Status,  ResultData.DecisionDate );

// التحقق من نجاح عملية التحديث.
      if Updated then
      begin

// إذا نجح تحديث قاعدة البيانات.
        // =================================================
        // نجح تحديث قاعدة البيانات
        //
// الرسالة RESULT عولجت بنجاح.
        // الرسالة RESULT تبقى مقروءة
// لذلك يمكن أن تبقى مقروءة.
        // لأنها عولجت بنجاح
// لأن البرنامج حفظ النتيجة بنجاح.
        // =================================================

      end
      else
      begin

// فشل تحديث قاعدة البيانات.
        // فشل تحديث قاعدة البيانات
        //
// نعيد الرسالة إلى غير مقروءة.
        // نعيد الرسالة إلى غير مقروءة
// حتى يستطيع البرنامج محاولة معالجتها مرة أخرى.
        // لكي تتم معالجتها في المرة القادمة

// إعادة الرسالة إلى غير مقروءة.
        FIMAP.MarkAsUnread( MailIndex  );

      end;

    end;

// بعد معالجة الرسائل، نعيد تحميل الطلبات من قاعدة البيانات.
    // =====================================================
// الهدف هو الحصول على البيانات المحدثة.
    // إعادة تحميل قاعدة البيانات
    // =====================================================

// فتح الطلبات من جديد.
    FDB.OpenRequests;

// تحديث عناصر الواجهة.
    // =====================================================
    // تحديث الواجهة
    // =====================================================

// عرض الطلب الحالي بعد وصول النتيجة.
    ShowCurrentRequest;

// finally يضمن تنفيذ قطع الاتصال في النهاية.
  finally

// قطع اتصال IMAP بعد الانتهاء من قراءة البريد.
    // قطع اتصال IMAP
    FIMAP.Disconnect;

  end;

end;
// إجراء يعيد تحميل الطلب الموجود باستخدام FCurrentGUID.
 procedure TEmployee.LoadLastRequest;
begin
// البحث عن الطلب الحالي بواسطة المعرف الفريد.
  if not FDB.GetRequestByGUID(FCurrentGUID) then
    Exit;

// عرض بيانات الطلب على الواجهة.
  // عرض البيانات في الواجهة
// عرض معرف الطلب.
  n_req.Caption := FDB.Query.FieldByName('RequestGUID').AsString;

// عرض المهمة.
  mis.Caption :=
    FDB.Query.FieldByName('Mission').AsString;

// عرض وصف الطلب داخل Memo2.
  Memo2.Lines.Text :=
    FDB.Query.FieldByName('Description').AsString;

// عرض حالة الطلب الحالية.
  stat.Caption :=
    FDB.Query.FieldByName('Status').AsString;
end;

// بداية إجراء إرسال طلب جديد إلى المدير.
procedure TEmployee.Button1Click(Sender: TObject);
var
// بنية تحتوي كل بيانات الطلب.
  Request: TRequestData;
// النص الذي سيحمل بيانات الطلب بصيغة JSON.
  JSONText: String;
// متغير يحمل المعرف الفريد للطلب.
  GUID: String;
begin
// تعيين FCurrentGUID من GUID.
FCurrentGUID := GUID;
// التحقق من أن اسم الموظف تم إدخاله.
  if Trim(Edit1.Text) = '' then
  begin
// رسالة للمستخدم إذا كان الاسم فارغًا.
    ShowMessage('أدخل اسم الموظف');
    Exit;
  end;

// التحقق من إدخال بريد المدير.
  if Trim(Edit2.Text) = '' then
  begin
// إعلام المستخدم بأن بريد المدير مطلوب.
    ShowMessage('أدخل بريد المدير');
    Exit;
  end;

// التحقق من إدخال المهمة.
  if Trim(Edit3.Text) = '' then
  begin
// إعلام المستخدم بأن المهمة مطلوبة.
    ShowMessage('أدخل المهمة');
    Exit;
  end;

// إنشاء معرف فريد جديد للطلب.
  GUID := TGUID.NewGuid.ToString;

// تحديد نوع الرسالة على أنها REQUEST.
  Request.RequestType := 'REQUEST';

// وضع المعرف الفريد داخل الطلب.
  Request.RequestGUID := GUID;

// أخذ اسم الموظف من Edit1.
  Request.EmployeeName := Edit1.Text;

// تحديد بريد الموظف الذي سيرسل الطلب.
  Request.EmployeeEmail := 'djallel@gmail.com';

// أخذ بريد المدير من Edit2.
  Request.ManagerEmail := Edit2.Text;

// أخذ المهمة من Edit3.
  Request.Mission := Edit3.Text;

// أخذ وصف الطلب من Memo1.
  Request.Description := Memo1.Text;

// تسجيل تاريخ ووقت إنشاء الطلب.
  Request.DateRequest := DateTimeToStr(Now);

// الحالة الأولية للطلب هي Pending.
  Request.Status := 'Pending';

// لا يوجد تعليق من المدير في هذه المرحلة.
  Request.Comment := '';

// تحويل بيانات الطلب إلى نص JSON.
  JSONText := TJSONHelper.RequestToJSON(Request);

// إرسال الطلب إلى المدير عبر خادم SMTP الخاص بـ Gmail.
  if FSMTP.SendMail( 'smtp.gmail.com', 587, 'djallel@gmail.com',  'xvml qjvz jtxi yxuk', 'djallel@gmail.com',  Edit2.Text, 'REQUEST',  JSONText) then
  begin

// بعد نجاح إرسال البريد، نحفظ الطلب أيضًا في قاعدة بيانات الموظف.
  // حفظ الطلب في قاعدة بيانات الموظف
// إدخال الطلب في قاعدة البيانات.
  if FDB.InsertRequest(
    Request.RequestGUID,
    Request.EmployeeName,
    Request.EmployeeEmail,
    Request.ManagerEmail,
    Request.Mission,
    Request.Description,
    Request.DateRequest,
    'Pending'
  ) then  begin

// إعادة تحميل البيانات من قاعدة البيانات.
          // إعادة تحميل البيانات من قاعدة البيانات
            FDB.OpenRequests;

// جعل الطلب الجديد هو الطلب المعروض حاليًا.
            // الطلب الجديد موجود في أول سجل
// وضع المؤشر على أول سجل.
                 FCurrentRequest := 0;

// تحديث واجهة المستخدم.
            // تحديث الواجهة
// عرض الطلب الجديد في الواجهة.
           ShowCurrentRequest;

// إخبار الموظف بأن الإرسال والحفظ نجحا.
          ShowMessage('تم إرسال الطلب وحفظه في قاعدة البيانات');


         end
       else
      begin
// البريد أرسل بنجاح لكن حفظ الطلب في قاعدة البيانات فشل.
      ShowMessage('تم إرسال الإيميل، لكن فشل حفظ الطلب في قاعدة البيانات');
       end;

  end
  else
  begin
// في حالة فشل SMTP، نعرض رسالة خطأ.
  ShowMessage('فشل إرسال البريد');
 end;
end;


// بداية إجراء عرض الطلب الحالي.
procedure TEmployee.ShowCurrentRequest;
var
// عدد الطلبات الموجودة في قاعدة البيانات.
  TotalRequests: Integer;
begin

// التأكد من أن الاستعلام نشط قبل قراءة البيانات.
  if not FDB.Query.Active then
    Exit;

// الحصول على عدد السجلات.
  TotalRequests := FDB.Query.RecordCount;

// التحقق هل توجد طلبات أصلًا.
  if TotalRequests = 0 then
  begin
// إذا لم توجد طلبات، نعرض صفر.
    n_req.Caption := '0';
// تغيير النص المعروض للمهمة.
    Label8.Caption := 'Mission :';
// عرض رسالة تفيد بعدم وجود طلبات.
    stat.Caption := 'No Requests';
// مسح محتوى Memo.
    Memo1.Clear;
    Exit;
  end;

// التأكد من أن المؤشر لا يصبح أقل من أول سجل.
  // التأكد من أن رقم السجل صحيح
// إذا كان المؤشر سالبًا نعيده إلى صفر.
  if FCurrentRequest < 0 then
    FCurrentRequest := 0;

// التأكد من عدم تجاوز آخر سجل.
  if FCurrentRequest >= TotalRequests then FCurrentRequest := TotalRequests - 1;

// الانتقال إلى السجل المطلوب.
  // الانتقال إلى السجل
// RecNo يبدأ من 1، بينما FCurrentRequest يبدأ من 0، لذلك نضيف 1.
  FDB.Query.RecNo := FCurrentRequest + 1;

// عرض المعرف الفريد للطلب.
  // عرض رقم الطلب الحالي
  n_req.Caption := FDB.Query.FieldByName('RequestGUID').AsString;

// عرض المهمة.
  // عرض المهمة
  mis.Caption :=  FDB.Query.FieldByName('Mission').AsString;

// عرض تاريخ إرسال الطلب.
  datsnd.Caption :=  FDB.Query.FieldByName('SendDate').AsString;

// عرض تاريخ استلام النتيجة.
  datrsv.Caption := FDB.Query.FieldByName('ReceiveDate').AsString;

// عرض وصف الطلب.
  // عرض الوصف
// وضع وصف الطلب داخل Memo2.
  Memo2.Lines.Text := FDB.Query.FieldByName('Description').AsString;

// عرض حالة الطلب.
  // عرض الحالة
// قراءة الحالة من قاعدة البيانات وعرضها.
  stat.Caption := FDB.Query.FieldByName('Status').AsString;

end;


// بداية حدث Timer1.
procedure TEmployee.Timer1Timer(Sender: TObject);
begin
// في كل مرة ينتهي فيها المؤقت يتم فحص البريد.
  CheckResultMail;
end;

// بداية زر الانتقال إلى الطلب التالي.
procedure TEmployee.Button2Click(Sender: TObject);
begin
// لا نتابع إذا كان الاستعلام غير نشط.
  if not FDB.Query.Active then
    Exit;

// التحقق هل يوجد طلب آخر بعد الطلب الحالي.
  if FCurrentRequest < FDB.Query.RecordCount - 1 then
  begin
// الانتقال إلى السجل التالي.
    Inc(FCurrentRequest);
// تحديث الواجهة لعرض الطلب الجديد.
    ShowCurrentRequest;
  end
  else
  begin
// إذا وصلنا إلى آخر طلب.
    ShowMessage('هذا هو آخر طلب');
  end;
end;

// بداية زر الرجوع إلى الطلب السابق.
procedure TEmployee.Button3Click(Sender: TObject);
begin
// لا نتابع إذا كان الاستعلام غير نشط.
  if not FDB.Query.Active then
    Exit;

// التحقق هل يوجد طلب سابق.
  if FCurrentRequest > 0 then
  begin
// الرجوع سجلًا واحدًا.
    Dec(FCurrentRequest);
// تحديث الواجهة.
    ShowCurrentRequest;
  end
  else
  begin
// إذا كان الطلب الحالي هو أول طلب.
    ShowMessage('هذا هو أول طلب');
  end;
end;

// بداية إجراء إغلاق الفورم.
procedure TEmployee.FormClose(Sender: TObject; var Action: TCloseAction);
begin
// إيقاف المؤقت حتى لا يستمر في فحص البريد.
  Timer1.Enabled := false;
// إظهار الفورم الثاني الموجود في البرنامج.
Form2.show;
end;

// بداية إجراء تدمير الفورم وتحرير الكائنات.
procedure TEmployee.FormDestroy(Sender: TObject);
begin
// تحرير كائن SMTP من الذاكرة.
  FSMTP.Free;
// تحرير كائن قاعدة البيانات من الذاكرة.
  FDB.Free;
end;

// بداية إجراء إظهار فورم الموظف.
procedure TEmployee.FormShow(Sender: TObject);
begin

// البدء من أول طلب.
  FCurrentRequest := 0;

// الاتصال بقاعدة بيانات الموظف الموجودة داخل مجلد Data بجانب البرنامج.
  DataModule1.ConnectToDatabase( ExtractFilePath(Application.ExeName) + '\Data\Employee.db');

// إنشاء كائن SMTP لإرسال الطلبات.
  FSMTP := TSMTPMail.Create;
// إنشاء كائن IMAP لاستقبال النتائج.
  FIMAP := TIMAPMail.Create;

// إنشاء كائن EmployeeDB وربطه باتصال UniDAC.
  FDB := TEmployeeDB.Create( DataModule1.UniConnection );

// التأكد من نجاح الاتصال بقاعدة بيانات الموظف.
  if not FDB.Connect then
  begin
// إذا فشل الاتصال نعرض رسالة ونوقف التهيئة.
    ShowMessage('فشل الاتصال بقاعدة بيانات الموظف');
    Exit;
  end;

// تحميل الطلبات الموجودة في قاعدة البيانات.
  FDB.OpenRequests;
// عرض الطلب الحالي على الواجهة.
  ShowCurrentRequest;

// تحديد زمن المؤقت بخمسة آلاف ميلي ثانية، أي خمس ثوانٍ.
  Timer1.Interval := 5000;
// تشغيل المؤقت حتى يبدأ فحص البريد تلقائيًا.
  Timer1.Enabled := True;

end;

end.
