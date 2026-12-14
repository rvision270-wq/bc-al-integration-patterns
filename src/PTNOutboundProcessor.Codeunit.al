codeunit 50103 "PTN Outbound Processor"
{
    TableNo = "Job Queue Entry";

    // Schedule this codeunit as a recurring Job Queue Entry (for example every 5 minutes).
    trigger OnRun()
    begin
        ProcessPending();
    end;

    procedure ProcessPending()
    var
        IntegrationSetup: Record "PTN Integration Setup";
        OutboundMessage: Record "PTN Outbound Message";
        MessageToSend: Record "PTN Outbound Message";
    begin
        if not IntegrationSetup.Get() then
            exit;
        if not IntegrationSetup.Enabled then
            exit;

        OutboundMessage.SetCurrentKey(Status, "Entry No.");
        OutboundMessage.SetRange(Status, OutboundMessage.Status::Pending);
        if OutboundMessage.FindSet() then
            repeat
                MessageToSend.Get(OutboundMessage."Entry No.");
                ProcessMessage(MessageToSend, IntegrationSetup);
                // Each message is its own unit of work: one failure never blocks the rest.
                Commit();
            until OutboundMessage.Next() = 0;
    end;

    local procedure ProcessMessage(var OutboundMessage: Record "PTN Outbound Message"; IntegrationSetup: Record "PTN Integration Setup")
    var
        HttpSender: Codeunit "PTN Http Sender";
        StatusCode: Integer;
        ErrorText: Text;
    begin
        OutboundMessage.Attempts += 1;
        if HttpSender.TrySend(OutboundMessage, IntegrationSetup, StatusCode, ErrorText) then begin
            OutboundMessage.Status := OutboundMessage.Status::Sent;
            OutboundMessage."Sent At" := CurrentDateTime();
            OutboundMessage."Last Error" := '';
        end else begin
            OutboundMessage."Last Error" := CopyStr(ErrorText, 1, MaxStrLen(OutboundMessage."Last Error"));
            if OutboundMessage.Attempts >= IntegrationSetup."Max. Attempts" then
                OutboundMessage.Status := OutboundMessage.Status::Failed;
        end;
        OutboundMessage."Response Status Code" := StatusCode;
        OutboundMessage.Modify(true);
    end;
}
