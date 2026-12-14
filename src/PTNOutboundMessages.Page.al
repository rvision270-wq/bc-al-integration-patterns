page 50101 "PTN Outbound Messages"
{
    Caption = 'Outbound Messages';
    PageType = List;
    SourceTable = "PTN Outbound Message";
    SourceTableView = sorting("Entry No.") order(descending);
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Messages)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the number of the message.';
                }
                field("Message Type"; Rec."Message Type")
                {
                    ToolTip = 'Specifies what kind of business event the message describes.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Specifies the document the message was created for.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies whether the message is pending, sent or failed.';
                    StyleExpr = StatusStyle;
                }
                field(Attempts; Rec.Attempts)
                {
                    ToolTip = 'Specifies how many times sending was tried.';
                }
                field("Response Status Code"; Rec."Response Status Code")
                {
                    ToolTip = 'Specifies the HTTP status code of the last attempt.';
                }
                field("Last Error"; Rec."Last Error")
                {
                    ToolTip = 'Specifies the error from the last failed attempt.';
                }
                field("Created At"; Rec."Created At")
                {
                    ToolTip = 'Specifies when the message was queued.';
                }
                field("Sent At"; Rec."Sent At")
                {
                    ToolTip = 'Specifies when the message was delivered.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessNow)
            {
                Caption = 'Process Pending Now';
                Image = Start;
                ToolTip = 'Sends all pending messages now instead of waiting for the job queue.';

                trigger OnAction()
                var
                    OutboundProcessor: Codeunit "PTN Outbound Processor";
                begin
                    OutboundProcessor.ProcessPending();
                    CurrPage.Update(false);
                end;
            }
            action(Retry)
            {
                Caption = 'Retry Selected';
                Image = Refresh;
                ToolTip = 'Puts the selected failed messages back in the queue.';

                trigger OnAction()
                var
                    OutboundMessage: Record "PTN Outbound Message";
                begin
                    CurrPage.SetSelectionFilter(OutboundMessage);
                    OutboundMessage.SetRange(Status, OutboundMessage.Status::Failed);
                    OutboundMessage.ModifyAll(Attempts, 0);
                    OutboundMessage.ModifyAll(Status, OutboundMessage.Status::Pending);
                    CurrPage.Update(false);
                end;
            }
            action(ShowPayload)
            {
                Caption = 'Show Payload';
                Image = View;
                ToolTip = 'Shows the JSON that was, or will be, sent.';

                trigger OnAction()
                begin
                    Message('%1', Rec.GetPayload());
                end;
            }
        }
        area(Promoted)
        {
            actionref(ProcessNow_Promoted; ProcessNow)
            {
            }
            actionref(Retry_Promoted; Retry)
            {
            }
            actionref(ShowPayload_Promoted; ShowPayload)
            {
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Sent:
                StatusStyle := 'Favorable';
            Rec.Status::Failed:
                StatusStyle := 'Unfavorable';
            else
                StatusStyle := 'Standard';
        end;
    end;
}
