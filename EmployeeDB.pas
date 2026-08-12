unit EmployeeDB;

interface

uses
  System.SysUtils,
  System.Classes,
  Data.DB,
  Uni,
  MemDS,
  DBAccess;

type
  TEmployeeDB = class
  private
    FConnection: TUniConnection;
    FQuery: TUniQuery;

  public

    constructor Create(AConnection: TUniConnection);
    destructor Destroy; override;

    function Connect: Boolean;
    procedure Disconnect;

    function RequestExists(const AGUID: String): Boolean;

    function InsertRequest( const AGUID: String;
      const AEmployeeName: String;
      const AEmployeeEmail: String;
      const AManagerEmail: String;
      const AMission: String;
      const ADescription: String;
      const ADateRequest: String;
      const AStatus: String): Boolean;


    function UpdateStatus(
      const AGUID: String;
      const AStatus: String;
      const AReceiveDate: String): Boolean;



    function DeleteRequest(
      const AGUID: String): Boolean;

    function GetRequestByGUID(
      const AGUID: String): Boolean;

    function OpenRequests: Boolean;

    function Refresh: Boolean;

    property Query: TUniQuery read FQuery;

  end;

implementation

constructor TEmployeeDB.Create(AConnection: TUniConnection);
begin

  inherited Create;

  FConnection := AConnection;

  FQuery := TUniQuery.Create(nil);
  FQuery.Connection := FConnection;

end;

destructor TEmployeeDB.Destroy;
begin

  FQuery.Free;

  inherited;

end;

function TEmployeeDB.Connect: Boolean;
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

procedure TEmployeeDB.Disconnect;
begin

  if FConnection.Connected then
    FConnection.Disconnect;

end;

function TEmployeeDB.RequestExists( const AGUID: String): Boolean;
begin

  FQuery.Close;

  FQuery.SQL.Clear;

  FQuery.SQL.Add('SELECT ID FROM Requests WHERE RequestGUID=:GUID');

  FQuery.ParamByName('GUID').AsString := AGUID;

  FQuery.Open;

  Result := not FQuery.IsEmpty;

end;

function TEmployeeDB.InsertRequest(  const AGUID, AEmployeeName,  AEmployeeEmail, AManagerEmail,
  AMission, ADescription,  ADateRequest,  AStatus: String): Boolean;
 begin

  Result := False;

  try

    FQuery.Close;

    FQuery.SQL.Clear;

    FQuery.SQL.Add('INSERT INTO Requests(');

    FQuery.SQL.Add('RequestGUID,EmployeeName,EmployeeEmail,ManagerEmail,Mission,Description,DateRequest,Status,SendDate )');

    FQuery.SQL.Add( 'VALUES(:GUID,:EMP,:EMAIL,:MANAGER,:MISSION,:DESC,:DATE,:STATUS,:SENDDATE )');


    FQuery.ParamByName('GUID').AsString := AGUID;
    FQuery.ParamByName('EMP').AsString := AEmployeeName;
    FQuery.ParamByName('EMAIL').AsString := AEmployeeEmail;
    FQuery.ParamByName('MANAGER').AsString := AManagerEmail;
    FQuery.ParamByName('MISSION').AsString := AMission;
    FQuery.ParamByName('DESC').AsString := ADescription;
    FQuery.ParamByName('DATE').AsString := ADateRequest;
    FQuery.ParamByName('STATUS').AsString := AStatus;
    FQuery.ParamByName('SENDDATE').AsString := DateTimeToStr(Now);

    FQuery.ExecSQL;

    Result := True;

  except

    Result := False;

  end;





 end;

 function TEmployeeDB.UpdateStatus( const AGUID: String;const AStatus: String; const AReceiveDate: String): Boolean;
begin
  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('UPDATE Requests');
    FQuery.SQL.Add('SET');
    FQuery.SQL.Add('Status=:STATUS,');
    FQuery.SQL.Add('ReceiveDate=:RECEIVE');
    FQuery.SQL.Add('WHERE RequestGUID=:GUID');

    FQuery.ParamByName('STATUS').AsString := AStatus;
    FQuery.ParamByName('RECEIVE').AsString := AReceiveDate;
    FQuery.ParamByName('GUID').AsString := AGUID;

    FQuery.ExecSQL;

    Result := (FQuery.RowsAffected > 0);

  except
    Result := False;
  end;
end;


function TEmployeeDB.DeleteRequest( const AGUID: String): Boolean;
begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('DELETE FROM Requests WHERE RequestGUID=:GUID');

    FQuery.ParamByName('GUID').AsString := AGUID;

    FQuery.ExecSQL;

    Result := (FQuery.RowsAffected > 0);

  except
    Result := False;
  end;

end;


function TEmployeeDB.GetRequestByGUID( const AGUID: String): Boolean;
begin

  FQuery.Close;
  FQuery.SQL.Clear;

  FQuery.SQL.Add('SELECT * FROM Requests WHERE RequestGUID=:GUID ');

  FQuery.ParamByName('GUID').AsString := AGUID;

  FQuery.Open;

  Result := not FQuery.IsEmpty;

end;


function TEmployeeDB.OpenRequests: Boolean;
begin

  Result := False;

  try

    FQuery.Close;
    FQuery.SQL.Clear;

    FQuery.SQL.Add('SELECT * FROM Requests ORDER BY ID DESC');

    FQuery.Open;

    Result := True;

  except
    Result := False;
  end;

end;


function TEmployeeDB.Refresh: Boolean;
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
