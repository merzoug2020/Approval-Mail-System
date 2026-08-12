object DataModule1: TDataModule1
  OldCreateOrder = False
  Height = 449
  Width = 865
  object IdSMTP1: TIdSMTP
    SASLMechanisms = <>
    Left = 752
    Top = 32
  end
  object IdMessage1: TIdMessage
    AttachmentEncoding = 'UUE'
    BccList = <>
    CCList = <>
    Encoding = meDefault
    FromList = <
      item
      end>
    Recipients = <>
    ReplyTo = <>
    ConvertPreamble = True
    Left = 744
    Top = 112
  end
  object IdIMAP41: TIdIMAP4
    SASLMechanisms = <>
    MilliSecsToWaitToClearBuffer = 10
    Left = 736
    Top = 216
  end
  object IdSSLIOHandlerSocketOpenSSL1: TIdSSLIOHandlerSocketOpenSSL
    MaxLineAction = maException
    Port = 0
    DefaultPort = 0
    SSLOptions.Mode = sslmUnassigned
    SSLOptions.VerifyMode = []
    SSLOptions.VerifyDepth = 0
    Left = 736
    Top = 304
  end
  object UniConnection: TUniConnection
    ProviderName = 'SQLite'
    Database = 
      'C:\Users\Cyber Deve\Desktop\approval process by email notificati' +
      'on\Win32\Debug\Data\Employee.db'
    LoginPrompt = False
    Left = 56
    Top = 24
  end
  object SQLiteUniProvider1: TSQLiteUniProvider
    Left = 176
    Top = 24
  end
  object Requests: TUniQuery
    Connection = UniConnection
    SQL.Strings = (
      'select * from Requests')
    Left = 48
    Top = 104
  end
end
