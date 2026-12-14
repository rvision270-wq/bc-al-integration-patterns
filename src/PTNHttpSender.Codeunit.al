codeunit 50102 "PTN Http Sender"
{
    Access = Internal;

    var
        HttpErrorLbl: Label 'The endpoint returned HTTP %1: %2', Comment = '%1 = HTTP status code, %2 = response body';

    procedure TrySend(OutboundMessage: Record "PTN Outbound Message"; IntegrationSetup: Record "PTN Integration Setup"; var StatusCode: Integer; var ErrorText: Text): Boolean
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestHeaders: HttpHeaders;
        ResponseText: Text;
    begin
        StatusCode := 0;
        ErrorText := '';

        Content.WriteFrom(OutboundMessage.GetPayload());
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        Request.Method := 'POST';
        Request.SetRequestUri(IntegrationSetup."Endpoint URL");
        Request.Content := Content;
        Request.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Accept', 'application/json');
        // Same key on every retry, so the receiver can ignore duplicates.
        RequestHeaders.Add('Idempotency-Key', Format(OutboundMessage.SystemId, 0, 4));
        if IntegrationSetup.HasApiKey() then
            RequestHeaders.Add('x-api-key', IntegrationSetup.GetApiKey());

        Client.Timeout := IntegrationSetup."Timeout (ms)";
        if not Client.Send(Request, Response) then begin
            ErrorText := GetLastErrorText();
            exit(false);
        end;

        StatusCode := Response.HttpStatusCode();
        if Response.IsSuccessStatusCode() then
            exit(true);

        Response.Content.ReadAs(ResponseText);
        ErrorText := StrSubstNo(HttpErrorLbl, StatusCode, ResponseText);
        exit(false);
    end;
}
