unit ManagerDB;

interface

uses
  System.SysUtils,
  System.Classes,
  Data.DB,
  Uni,
  DBAccess,
  MemDS;

type
  TManagerDB = class
  private
    FConnection: TUniConnection;
    FQuery: TUniQuery;

  public
    constructor Create(AConnection: TUniConnection);
    destructor Destroy; override;

    function Connect: Boolean;
    procedure Disconnect;

    function RequestExists(const AGUID: String): Boolean;

    function InsertRequest(
      const AGUID: String; const AEmployeeName: String; const AEmployeeEmail: String;
      const AManagerEmail: String; const AMission: String; const ADescription: String;
      const ADateRequest: String; const AStatus: String): Boolean;

    property Query: TUniQuery read FQuery;

    function UpdateStatus(  const AGUID: String; const AStatus: String; const AComment: String;  const ADecisionDate: String): Boolean;

    function DeleteRequest( const AGUID: String): Boolean;

    function GetRequestByGUID( const AGUID: String): Boolean;

     function OpenRequests: Boolean;

     function Refresh: Boolean;
  end;


implementation


constructor TManagerDB.Create(AConnection: TUniConnection);
begin
  inherited Create;

  FConnection := AConnection;

  FQuery := TUniQuery.Create(nil);
  FQuery.Connection := FConnection;
end;

destructor TManagerDB.Destroy;
begin
  FQuery.Free;
  inherited;
end;

function TManagerDB.Connect: Boolean;
begin
  Result := False;

  try
    if not FConnection.Connected then
      FConnection.Connect;

    Result := True;

  except
    Result := False;
  end;
end;

procedure TManagerDB.Disconnect;
begin
  if FConnection.Connected then
    FConnection.Disconnect;
end;

function TManagerDB.RequestExists(
  const AGUID: String): Boolean;
begin

  FQuery.Close;
  FQuery.SQL.Clear;

  FQuery.SQL.Add('SELECT ID FROM Requests WHERE RequestGUID=:GUID');

  FQuery.ParamByName('GUID').AsString := AGUID;

  FQuery.Open;

  Result := not FQuery.IsEmpty;

end;

function TManagerDB.InsertRequest(
  const AGUID: String;
  const AEmployeeName: String;
  const AEmployeeEmail: String;
  const AManagerEmail: String;
  const AMission: String;
  const ADescription: String;
  const ADateRequest: String;
  const AStatus: String): Boolean;
begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('INSERT INTO Requests(');
    FQuery.SQL.Add('RequestGUID,EmployeeName,EmployeeEmail,ManagerEmail,Mission,Description,');
    FQuery.SQL.Add('DateRequest,Status)');
    FQuery.SQL.Add('VALUES(:GUID,:EMP,:EMAIL,:MANAGER,:MISSION,:DESC,:DATE,:STATUS)');

    FQuery.ParamByName('GUID').AsString := AGUID;
    FQuery.ParamByName('EMP').AsString := AEmployeeName;
    FQuery.ParamByName('EMAIL').AsString := AEmployeeEmail;
    FQuery.ParamByName('MANAGER').AsString := AManagerEmail;
    FQuery.ParamByName('MISSION').AsString := AMission;
    FQuery.ParamByName('DESC').AsString := ADescription;
    FQuery.ParamByName('DATE').AsString := ADateRequest;
    FQuery.ParamByName('STATUS').AsString := AStatus;

    FQuery.ExecSQL;

    Result := True;

  except
    Result := False;
  end;

end;

function TManagerDB.UpdateStatus( const AGUID: String; const AStatus: String;
  const AComment: String;
  const ADecisionDate: String): Boolean;
begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('UPDATE Requests');
    FQuery.SQL.Add('SET');
    FQuery.SQL.Add('Status=:STATUS,');
    FQuery.SQL.Add('DecisionDate=:DATE,');
    FQuery.SQL.Add('Comment=:COMMENT');
    FQuery.SQL.Add('WHERE RequestGUID=:GUID');

    FQuery.ParamByName('STATUS').AsString := AStatus;
    FQuery.ParamByName('DATE').AsString := ADecisionDate;
    FQuery.ParamByName('COMMENT').AsString := AComment;
    FQuery.ParamByName('GUID').AsString := AGUID;

    FQuery.ExecSQL;

    Result := (FQuery.RowsAffected > 0);

  except
    Result := False;
  end;

end;


function TManagerDB.DeleteRequest(
  const AGUID: String): Boolean;
 begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('DELETE FROM Requests');
    FQuery.SQL.Add('WHERE RequestGUID=:GUID');

    FQuery.ParamByName('GUID').AsString := AGUID;

    FQuery.ExecSQL;

    Result := (FQuery.RowsAffected > 0);

  except
    Result := False;
  end;

 end;


function TManagerDB.GetRequestByGUID(
  const AGUID: String): Boolean;
begin

  FQuery.Close;
  FQuery.SQL.Clear;

  FQuery.SQL.Add('SELECT *');
  FQuery.SQL.Add('FROM Requests');
  FQuery.SQL.Add('WHERE RequestGUID=:GUID');

  FQuery.ParamByName('GUID').AsString := AGUID;

  FQuery.Open;

  Result := not FQuery.IsEmpty;

end;


 function TManagerDB.OpenRequests: Boolean;
 begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('SELECT *');
    FQuery.SQL.Add('FROM Requests');
    FQuery.SQL.Add('ORDER BY ID DESC');

    FQuery.Open;

    Result := True;

  except
    Result := False;
  end;

 end;


 function TManagerDB.Refresh: Boolean;
 begin

  Result := False;

  try

    if FQuery.Active then
      FQuery.Refresh
    else
      OpenRequests;

    Result := True;

  except
    Result := False;
  end;

 end;

end.
