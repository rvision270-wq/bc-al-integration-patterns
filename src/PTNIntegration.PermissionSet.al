permissionset 50100 "PTN Integration"
{
    Caption = 'Integration Patterns';
    Assignable = true;
    Permissions =
        tabledata "PTN Integration Setup" = RIMD,
        tabledata "PTN Outbound Message" = RIMD,
        table "PTN Integration Setup" = X,
        table "PTN Outbound Message" = X,
        page "PTN Integration Setup" = X,
        page "PTN Outbound Messages" = X,
        page "PTN Customer API" = X,
        codeunit "PTN Sales Events" = X,
        codeunit "PTN Payload Builder" = X,
        codeunit "PTN Http Sender" = X,
        codeunit "PTN Outbound Processor" = X;
}
