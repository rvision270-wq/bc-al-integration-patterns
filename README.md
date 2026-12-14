# BC Integration Patterns

Reference AL patterns for **reliable outbound integrations from Dynamics 365 Business Central**.

> Written from scratch for this repository as a public sample. It contains no code, data or configuration from any employer or client. Review and test it in a sandbox before using it in production.

<p align="center">
  <img src="./docs/outbox-pattern.svg" width="100%" alt="Transactional outbox pattern for Business Central" />
</p>

## The problem

A common first attempt at integration is to call the external API straight from a posting event. That has three problems:

1. **Posting waits for the network.** A slow or unavailable endpoint slows down or blocks invoice posting.
2. **Data can drift.** If the HTTP call succeeds but posting later rolls back, the other system holds an invoice that doesn't exist in BC.
3. **Failures disappear.** There is no record of what failed, and no simple way to retry it.

## The pattern: transactional outbox

| Step | Where | What happens |
|---|---|---|
| 1 | Posting transaction | An event subscriber on `Sales-Post` writes a JSON message to the **outbox table** with status `Pending`. It commits or rolls back together with the invoice. |
| 2 | Job Queue | A processor reads pending messages and sends each one with `HttpClient`. Every message is committed on its own, so one failure never blocks the rest. |
| 3 | Receiver | Every request carries an `Idempotency-Key` header, which stays the same across retries, so the receiver can safely ignore duplicates. |
| 4 | Operations | Failed messages stay visible with their HTTP status and error. Users can view the payload and retry from the list page. |

## What's inside

| Object | Type | Purpose |
|---|---|---|
| `PTN Integration Setup` | Table + Card page | Endpoint, enable switch, retry limit and timeout. The API key is kept in **isolated storage as `SecretText`**, never in a table field. |
| `PTN Outbound Message` | Table + List page | The outbox: payload, status, attempts, last error and timestamps. Actions to process now, retry and show the payload. |
| `PTN Sales Events` | Codeunit | Subscribes to `OnAfterPostSalesDoc` and queues posted invoices. It skips preview posting. |
| `PTN Payload Builder` | Codeunit | Builds the invoice JSON with `JsonObject` and `JsonArray`, using `SetLoadFields` for lean reads. |
| `PTN Http Sender` | Codeunit | Sends the HTTP POST with headers, timeout and idempotency key, and turns failures into readable errors. |
| `PTN Outbound Processor` | Codeunit | Job Queue entry point. It handles retries and marks messages as failed after the maximum number of attempts. |
| `PTN Customer API` | API page | A custom API v1.0 endpoint for customers, keyed on `SystemId`. |
| `PTN Integration` | Permission set | Access to all objects in the app. |

```
src/
├── PTNMessageStatus.Enum.al
├── PTNIntegrationSetup.Table.al
├── PTNIntegrationSetup.Page.al
├── PTNOutboundMessage.Table.al
├── PTNOutboundMessages.Page.al
├── PTNSalesEvents.Codeunit.al
├── PTNPayloadBuilder.Codeunit.al
├── PTNHttpSender.Codeunit.al
├── PTNOutboundProcessor.Codeunit.al
├── PTNCustomerAPI.Page.al
└── PTNIntegration.PermissionSet.al
```

## Try it in a sandbox

1. Clone the repository and open it in VS Code with the AL Language extension.
2. Download symbols for your sandbox. The app targets **Business Central 25 (runtime 14)**.
3. Publish the app, then in **Extension Management** allow HTTP requests for it (sandboxes block outbound HTTP by default).
4. Open **Integration Setup**, enter an HTTPS endpoint (a request-bin service works for testing) and an API key, and turn on **Enabled**.
5. Create a **Job Queue Entry** for codeunit `PTN Outbound Processor` that runs every few minutes.
6. Post a sales invoice, then open **Outbound Messages** to follow its status.

The custom API is available at:

```
GET /api/sujeettomar/integration/v1.0/companies({companyId})/customers
```

## Design decisions

- **Extend, don't modify.** Everything hangs off events, so the base app stays untouched and upgrade-safe.
- **No secrets in tables.** API keys are kept in isolated storage as `SecretText`, and the page variable is `[NonDebuggable]`.
- **Small, single-purpose codeunits.** Building the payload, sending it over HTTP and orchestrating retries are separate pieces, so each can be changed or tested on its own.
- **Explicit `Access = Internal`** on helper codeunits keeps the public surface small.

## Author

**Sujeet Tomar**, Dynamics 365 Business Central Technical Lead · [LinkedIn](https://www.linkedin.com/in/sujeet-tomar-51011821b) · [GitHub](https://github.com/rvision270-wq)

Released under the [MIT License](./LICENSE).
