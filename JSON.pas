unit JSON;

interface

uses
  System.SysUtils,
  System.JSON;

type
  TRequestData = record
    RequestType: String;
    RequestGUID: String;
    EmployeeName: String;
    EmployeeEmail: String;
    ManagerEmail: String;
    Mission: String;
    Description: String;
    DateRequest: String;
    Status: String;
    Comment: String;
  end;

  // نتيجة قرار المدير
  TResultData = record
    RequestType: String;
    RequestGUID: String;
    Status: String;
    Comment: String;
    DecisionDate: String;
  end;

  TJSONHelper = class
  public

    class function RequestToJSON(
      const AData: TRequestData): String;

    class function JSONToRequest(
      const AJSON: String;
      out AData: TRequestData): Boolean;

    // أضف هذه الدالتين
    class function ResultToJSON(
      const AData: TResultData): String;

    class function JSONToResult(
      const AJSON: String;
      out AData: TResultData): Boolean;

  end;

implementation

class function TJSONHelper.RequestToJSON(
  const AData: TRequestData): String;
var
  Obj: TJSONObject;
begin
  Obj := TJSONObject.Create;
  try
    Obj.AddPair('RequestType', AData.RequestType);
    Obj.AddPair('RequestGUID', AData.RequestGUID);
    Obj.AddPair('EmployeeName', AData.EmployeeName);
    Obj.AddPair('EmployeeEmail', AData.EmployeeEmail);
    Obj.AddPair('ManagerEmail', AData.ManagerEmail);
    Obj.AddPair('Mission', AData.Mission);
    Obj.AddPair('Description', AData.Description);
    Obj.AddPair('DateRequest', AData.DateRequest);
    Obj.AddPair('Status', AData.Status);
    Obj.AddPair('Comment', AData.Comment);

    Result := Obj.ToJSON;
  finally
    Obj.Free;
  end;
end;

class function TJSONHelper.JSONToRequest(
  const AJSON: String;
  out AData: TRequestData): Boolean;
var
  Obj: TJSONObject;
begin
  Result := False;

  Obj := TJSONObject.ParseJSONValue(AJSON) as TJSONObject;

  if Obj = nil then
    Exit;

  try
    AData.RequestType :=
      Obj.GetValue<string>('RequestType', '');

    AData.RequestGUID :=
      Obj.GetValue<string>('RequestGUID', '');

    AData.EmployeeName :=
      Obj.GetValue<string>('EmployeeName', '');

    AData.EmployeeEmail :=
      Obj.GetValue<string>('EmployeeEmail', '');

    AData.ManagerEmail :=
      Obj.GetValue<string>('ManagerEmail', '');

    AData.Mission :=
      Obj.GetValue<string>('Mission', '');

    AData.Description :=
      Obj.GetValue<string>('Description', '');

    AData.DateRequest :=
      Obj.GetValue<string>('DateRequest', '');

    AData.Status :=
      Obj.GetValue<string>('Status', '');

    AData.Comment :=
      Obj.GetValue<string>('Comment', '');

    Result := True;

  finally
    Obj.Free;
  end;
end;

{====================================================}
{ إنشاء JSON لنتيجة المدير }
{====================================================}

class function TJSONHelper.ResultToJSON(
  const AData: TResultData): String;
var
  Obj: TJSONObject;
begin
  Obj := TJSONObject.Create;

  try
    Obj.AddPair('RequestType', AData.RequestType);
    Obj.AddPair('RequestGUID', AData.RequestGUID);
    Obj.AddPair('Status', AData.Status);
    Obj.AddPair('Comment', AData.Comment);
    Obj.AddPair('DecisionDate', AData.DecisionDate);

    Result := Obj.ToJSON;

  finally
    Obj.Free;
  end;
end;

{====================================================}
{ قراءة JSON لنتيجة المدير }
{====================================================}

class function TJSONHelper.JSONToResult(
  const AJSON: String;
  out AData: TResultData): Boolean;
var
  Obj: TJSONObject;
begin
  Result := False;

  Obj := TJSONObject.ParseJSONValue(AJSON) as TJSONObject;

  if Obj = nil then
    Exit;

  try

    AData.RequestType :=
      Obj.GetValue<string>('RequestType', '');

    AData.RequestGUID :=
      Obj.GetValue<string>('RequestGUID', '');

    AData.Status :=
      Obj.GetValue<string>('Status', '');

    AData.Comment :=
      Obj.GetValue<string>('Comment', '');

    AData.DecisionDate :=
      Obj.GetValue<string>('DecisionDate', '');

    Result := True;

  finally
    Obj.Free;
  end;
end;

end.
