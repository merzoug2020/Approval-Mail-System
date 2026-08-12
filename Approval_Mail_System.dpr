program Approval_Mail_System;

uses
  Vcl.Forms,
  data in 'data.pas' {DataModule1: TDataModule},
  ApprovalEmployee in 'ApprovalEmployee.pas' {Employee},
  ApprovalManager in 'ApprovalManager.pas' {Manager},
  EmployeeDB in 'EmployeeDB.pas',
  ManagerDB in 'ManagerDB.pas',
  JSON in 'JSON.pas',
  SMTP in 'SMTP.pas',
  IMAP in 'IMAP.pas',
  How_Are_You in 'How_Are_You.pas' {Form2};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm2, Form2);
  Application.CreateForm(TDataModule1, DataModule1);
  Application.CreateForm(TEmployee, Employee);
  Application.CreateForm(TManager, Manager);
  Application.Run;
end.
