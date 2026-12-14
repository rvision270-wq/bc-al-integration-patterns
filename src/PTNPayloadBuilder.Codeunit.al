codeunit 50101 "PTN Payload Builder"
{
    Access = Internal;

    procedure BuildPostedInvoice(InvoiceNo: Code[20]) PayloadText: Text
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesInvoiceLine: Record "Sales Invoice Line";
        Root: JsonObject;
        Lines: JsonArray;
    begin
        SalesInvoiceHeader.SetLoadFields("No.", "Sell-to Customer No.", "Posting Date", "Currency Code", "External Document No.");
        SalesInvoiceHeader.Get(InvoiceNo);
        SalesInvoiceHeader.CalcFields(Amount, "Amount Including VAT");

        Root.Add('documentType', 'salesInvoice');
        Root.Add('number', SalesInvoiceHeader."No.");
        Root.Add('customerNumber', SalesInvoiceHeader."Sell-to Customer No.");
        Root.Add('externalDocumentNumber', SalesInvoiceHeader."External Document No.");
        Root.Add('postingDate', SalesInvoiceHeader."Posting Date");
        Root.Add('currencyCode', SalesInvoiceHeader."Currency Code");
        Root.Add('amountExcludingTax', SalesInvoiceHeader.Amount);
        Root.Add('amountIncludingTax', SalesInvoiceHeader."Amount Including VAT");

        SalesInvoiceLine.SetLoadFields("Document No.", "Line No.", Type, "No.", Description, Quantity, "Unit Price", "Line Amount");
        SalesInvoiceLine.SetRange("Document No.", InvoiceNo);
        SalesInvoiceLine.SetFilter(Type, '<>%1', SalesInvoiceLine.Type::" ");
        if SalesInvoiceLine.FindSet() then
            repeat
                Lines.Add(BuildLine(SalesInvoiceLine));
            until SalesInvoiceLine.Next() = 0;
        Root.Add('lines', Lines);

        Root.WriteTo(PayloadText);
    end;

    local procedure BuildLine(SalesInvoiceLine: Record "Sales Invoice Line") Line: JsonObject
    begin
        Line.Add('lineNumber', SalesInvoiceLine."Line No.");
        Line.Add('type', Format(SalesInvoiceLine.Type));
        Line.Add('number', SalesInvoiceLine."No.");
        Line.Add('description', SalesInvoiceLine.Description);
        Line.Add('quantity', SalesInvoiceLine.Quantity);
        Line.Add('unitPrice', SalesInvoiceLine."Unit Price");
        Line.Add('lineAmount', SalesInvoiceLine."Line Amount");
    end;
}
