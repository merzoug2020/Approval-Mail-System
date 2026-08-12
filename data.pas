unit data;

interface

uses
  System.SysUtils, System.Classes, IdIOHandler, IdIOHandlerSocket,
  IdIOHandlerStack, IdSSL, IdSSLOpenSSL, IdIMAP4, IdMessage, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase,
  IdMessageClient, IdSMTPBase, IdSMTP, Data.DB, DBAccess, Uni, UniProvider,
  SQLiteUniProvider, MemDS;

type
  TDataModule1 = class(TDataModule)
    IdSMTP1: TIdSMTP;
    IdMessage1: TIdMessage;
    IdIMAP41: TIdIMAP4;
    IdSSLIOHandlerSocketOpenSSL1: TIdSSLIOHandlerSocketOpenSSL;
    UniConnection: TUniConnection;
    SQLiteUniProvider1: TSQLiteUniProvider;
    Requests: TUniQuery;
  private
    { Déclarations privées }
  public
    { Déclarations publiques }

    procedure ConnectToDatabase( const ADatabase: string);
    procedure DisconnectDatabase;
  end;

var
  DataModule1: TDataModule1;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TDataModule1.ConnectToDatabase( const ADatabase: string);
begin

  if UniConnection.Connected then
    UniConnection.Disconnect;

  UniConnection.ProviderName := 'SQLite';

  UniConnection.Database := ADatabase;

  UniConnection.Connect;

end;

procedure TDataModule1.DisconnectDatabase;
begin

  if UniConnection.Connected then
    UniConnection.Disconnect;

end;

end.
