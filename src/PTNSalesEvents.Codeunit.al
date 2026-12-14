codeunit 50100 "PTN Sales Events"
{
    Access = Internal;
    Permissions = tabledata "PTN Outbound Message" = ri;

    var
        InvoiceMessageTypeTok: Label 'SALES-INVOICE', Locked = true;

    // Runs inside the posting transaction. No HTTP call happens here: the message is
    // written to the outbox and commits (or rolls back) together with the invoice.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnAfterPostSalesDoc, '', false, false)]
    local procedure QueueInvoiceOnAfterPostSalesDoc(SalesInvHdrNo: Code[20]; PreviewMode: Boolean)
    var
        IntegrationSetup: Record "PTN Integration Setup";
        OutboundMessage: Record "PTN Outbound Message";
        PayloadBuilder: Codeunit "PTN Payload Builder";
    begin
        if PreviewMode or (SalesInvHdrNo = '') then
            exit;
        if not IntegrationSetup.Get() then
            exit;
        if not IntegrationSetup.Enabled then
            exit;

        OutboundMessage.Init();
        OutboundMessage."Message Type" := InvoiceMessageTypeTok;
        OutboundMessage."Document No." := SalesInvHdrNo;
        OutboundMessage.Status := OutboundMessage.Status::Pending;
        OutboundMessage.SetPayload(PayloadBuilder.BuildPostedInvoice(SalesInvHdrNo));
        OutboundMessage.Insert(true);
    end;
}
