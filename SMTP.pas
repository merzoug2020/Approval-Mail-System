unit SMTP;

interface

uses
  System.SysUtils,
  IdSMTP,
  IdMessage,
  IdSSLOpenSSL,
  IdExplicitTLSClientServerBase,
    Vcl.Dialogs;
type
  TSMTPMail = class
  private

    FSMTP : TIdSMTP;
    FSSL  : TIdSSLIOHandlerSocketOpenSSL;
    FMsg  : TIdMessage;

  public

    constructor Create;
    destructor Destroy; override;

    function SendMail(
      const Host : String;
      const Port : Integer;
      const User : String;
      const Password : String;
      const FromMail : String;
      const ToMail : String;
      const Subject : String;
      const Body : String):Boolean;

  end;

implementation

constructor TSMTPMail.Create;
begin
  inherited Create;

  FSMTP := TIdSMTP.Create(nil);

  FSSL := TIdSSLIOHandlerSocketOpenSSL.Create(nil);

  FMsg := TIdMessage.Create(nil);

  FSMTP.IOHandler := FSSL;

  // Gmail Port 587 = STARTTLS
  FSMTP.UseTLS := utUseExplicitTLS;

  FSSL.SSLOptions.Mode := sslmClient;
end;

destructor TSMTPMail.Destroy;
begin

  if FSMTP.Connected then
    FSMTP.Disconnect;

  FMsg.Free;
  FSSL.Free;
  FSMTP.Free;

  inherited;

end;

function TSMTPMail.SendMail(  const Host : String;   const Port : Integer; const User : String;
      const Password : String; const FromMail : String; const ToMail : String; const Subject : String;
      const Body : String):Boolean;
 begin

   Result:=false;

  try

   FSMTP.Host := Host;
    FSMTP.Port := Port;
    FSMTP.Username := User;
    FSMTP.Password := Password;


    FSSL.SSLOptions.SSLVersions := [sslvTLSv1_2];

    FSSL.SSLOptions.Method:=sslvTLSv1_2;


    FSSL.SSLOptions.Mode := sslmClient;

    FMsg.Clear;

    FMsg.From.Address:=FromMail;

    FMsg.Recipients.Clear;

    FMsg.Recipients.Add.Address:=ToMail;

    FMsg.Subject:=Subject;

    FMsg.Body.Text:=Body;

    FSMTP.Connect;

          try
            FSMTP.Send(FMsg);
            Result := True;
          finally
            FSMTP.Disconnect;
          end;

   except
   on E: Exception do
   begin
    ShowMessage(E.Message);
    Result := False;
   end;
  end;

end;

end.
