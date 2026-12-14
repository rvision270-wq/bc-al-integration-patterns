table 50101 "PTN Outbound Message"
{
    Caption = 'Outbound Message';
    DataClassification = CustomerContent;
    LookupPageId = "PTN Outbound Messages";
    DrillDownPageId = "PTN Outbound Messages";

    fields
    {
        field(1; "Entry No."; BigInteger)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(10; "Message Type"; Code[30])
        {
            Caption = 'Message Type';
        }
        field(20; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(30; Status; Enum "PTN Message Status")
        {
            Caption = 'Status';
        }
        field(40; Attempts; Integer)
        {
            Caption = 'Attempts';
        }
        field(50; Payload; Blob)
        {
            Caption = 'Payload';
        }
        field(60; "Last Error"; Text[2048])
        {
            Caption = 'Last Error';
        }
        field(70; "Response Status Code"; Integer)
        {
            Caption = 'Response Status Code';
        }
        field(80; "Created At"; DateTime)
        {
            Caption = 'Created At';
        }
        field(90; "Sent At"; DateTime)
        {
            Caption = 'Sent At';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(StatusKey; Status, "Entry No.")
        {
        }
    }

    trigger OnInsert()
    begin
        "Created At" := CurrentDateTime();
    end;

    procedure SetPayload(PayloadText: Text)
    var
        OutStr: OutStream;
    begin
        Clear(Payload);
        Payload.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(PayloadText);
    end;

    procedure GetPayload() PayloadText: Text
    var
        InStr: InStream;
        Chunk: Text;
    begin
        CalcFields(Payload);
        if not Payload.HasValue() then
            exit('');
        Payload.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Chunk);
            PayloadText += Chunk;
        end;
    end;
}
