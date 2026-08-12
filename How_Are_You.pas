unit How_Are_You;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TForm2 = class(TForm)
    Button1: TButton;
    Button3: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Déclarations privées }
  public
    { Déclarations publiques }
  end;

var
  Form2: TForm2;

implementation

{$R *.dfm}

uses ApprovalEmployee, ApprovalManager;

procedure TForm2.Button1Click(Sender: TObject);
begin
  form2.Hide;
  Employee.show;
end;

procedure TForm2.Button3Click(Sender: TObject);
begin
  form2.Hide;
  Manager.show;
end;

end.
