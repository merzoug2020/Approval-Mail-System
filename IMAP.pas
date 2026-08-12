unit IMAP;

interface

uses
  System.SysUtils,
  System.Classes,
  IdIMAP4,
  IdMessage,
  IdSSLOpenSSL,
  IdExplicitTLSClientServerBase;

type

  TIMAPMail = class
  private

    FIMAP: TIdIMAP4;
    FSSL: TIdSSLIOHandlerSocketOpenSSL;
    FMsg: TIdMessage;

  public
   function MarkAsUnread( const Index: Integer): Boolean;

    constructor Create;
    destructor Destroy; override;

    function Connect( const Host: String;   const Port: Integer; const User: String;  const Password: String  ): Boolean;

    procedure Disconnect;

    function GetMailCount: Integer;

    function GetUnreadMailIndexes: TArray<Integer>;

    function ReadMail(  const Index: Integer;   out AFrom: String;  out ASubject: String;    out ABody: String ): Boolean;

    function MarkAsRead( const Index: Integer ): Boolean;

  end;

implementation

constructor TIMAPMail.Create;
begin

  inherited Create;

  FIMAP := TIdIMAP4.Create(nil);

  FSSL := TIdSSLIOHandlerSocketOpenSSL.Create(nil);

  FMsg := TIdMessage.Create(nil);

  FIMAP.IOHandler :=  FSSL;

  FIMAP.UseTLS :=  utUseImplicitTLS;

end;

destructor TIMAPMail.Destroy;
begin

  Disconnect;

  FMsg.Free;

  FSSL.Free;

  FIMAP.Free;

  inherited;

end;





function TIMAPMail.Connect( const Host: String; const Port: Integer; const User: String; const Password: String): Boolean;
begin

  Result := False;

  try

    FIMAP.Host := Host;

    FIMAP.Port := Port;

    FIMAP.Username := User;

    FIMAP.Password :=   Password;

    FSSL.SSLOptions.Method := sslvTLSv1_2;

    FSSL.SSLOptions.Mode := sslmClient;

    FIMAP.Connect;

    if not FIMAP.Connected then  Exit;

    FIMAP.SelectMailBox(  'INBOX' );

    Result :=  True;

  except

    Result := False;

  end;

end;

procedure TIMAPMail.Disconnect;
begin

  if FIMAP.Connected then FIMAP.Disconnect;

end;

function TIMAPMail.GetMailCount: Integer;
begin

  Result :=  0;

  if not FIMAP.Connected then
    Exit;

  Result :=
    FIMAP.MailBox.TotalMsgs;

end;

function TIMAPMail.GetUnreadMailIndexes:TArray<Integer>;
var

  SearchInfo: array of TIdIMAP4SearchRec;

  I: Integer;

begin

  SetLength(  Result, 0);

  if not FIMAP.Connected then
    Exit;

  SetLength( SearchInfo,  1);

  SearchInfo[0].SearchKey := skUnseen;

  FIMAP.SearchMailBox( SearchInfo );

  SetLength( Result,Length(  FIMAP.MailBox.SearchResult ));

  for I := 0 to High(  FIMAP.MailBox.SearchResult) do
  begin

    Result[I] :=  FIMAP.MailBox.SearchResult[I];

  end;

end;

function TIMAPMail.ReadMail( const Index: Integer; out AFrom: String;out ASubject: String; out ABody: String): Boolean;
begin

  Result :=  False;

  if not FIMAP.Connected then
    Exit;

  FMsg.Clear;

  if not FIMAP.Retrieve(  Index,  FMsg ) then
    Exit;

  AFrom :=   FMsg.From.Address;

  ASubject :=  FMsg.Subject;

  ABody :=FMsg.Body.Text;

  Result := True;

end;

function TIMAPMail.MarkAsRead( const Index: Integer): Boolean;
begin

  Result := False;

  if not FIMAP.Connected then
    Exit;

  try

    FIMAP.StoreFlags( Index,  sdAdd, [mfSeen] );

    Result :=  True;

  except

    Result := False;

  end;

end;

function TIMAPMail.MarkAsUnread( const Index: Integer): Boolean;
begin

  Result := False;

  if not FIMAP.Connected then
    Exit;

  try

    FIMAP.StoreFlags( Index, sdRemove, [mfSeen] );

    Result := True;

  except

    Result :=False;

  end;

end;


end.
