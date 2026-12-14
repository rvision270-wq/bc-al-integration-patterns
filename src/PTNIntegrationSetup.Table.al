table 50100 "PTN Integration Setup"
{
    Caption = 'Integration Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled';
        }
        field(20; "Endpoint URL"; Text[250])
        {
            Caption = 'Endpoint URL';
            ExtendedDatatype = URL;
        }
        field(30; "Max. Attempts"; Integer)
        {
            Caption = 'Max. Attempts';
            InitValue = 3;
            MinValue = 1;
        }
        field(40; "Timeout (ms)"; Integer)
        {
            Caption = 'Timeout (ms)';
            InitValue = 30000;
            MinValue = 1000;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        ApiKeyStorageKeyTok: Label 'PTN-API-KEY', Locked = true;

    procedure GetRecordOnce()
    begin
        if not Get() then begin
            Init();
            Insert();
        end;
    end;

    // The API key never goes into a table field: it lives in isolated storage,
    // scoped to this extension and company, and is handled as SecretText.
    procedure SetApiKey(NewApiKey: SecretText)
    begin
        if IsolatedStorage.Contains(ApiKeyStorageKeyTok, DataScope::Company) then
            IsolatedStorage.Delete(ApiKeyStorageKeyTok, DataScope::Company);
        if not NewApiKey.IsEmpty() then
            IsolatedStorage.Set(ApiKeyStorageKeyTok, NewApiKey, DataScope::Company);
    end;

    procedure GetApiKey() ApiKey: SecretText
    begin
        if IsolatedStorage.Contains(ApiKeyStorageKeyTok, DataScope::Company) then
            IsolatedStorage.Get(ApiKeyStorageKeyTok, DataScope::Company, ApiKey);
    end;

    procedure HasApiKey(): Boolean
    begin
        exit(IsolatedStorage.Contains(ApiKeyStorageKeyTok, DataScope::Company));
    end;
}
