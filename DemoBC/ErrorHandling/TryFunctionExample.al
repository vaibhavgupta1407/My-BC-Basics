codeunit 50120 "TryFunction Example"
{
    trigger OnRun()
    begin
        ProcessCustomer('10000');
        ProcessCustomer('INVALID-CUST');
    end;

    procedure ProcessCustomer(CustomerNo: Code[20])
    var
        ErrorText: Text;
    begin
        ClearLastError();

        if TryGetCustomer(CustomerNo) then
            Message('Customer %1 found successfully.', CustomerNo)
        else begin
            ErrorText := GetLastErrorText();
            Message('Error: %1', ErrorText);
        end;
    end;

    [TryFunction]
    local procedure TryGetCustomer(CustomerNo: Code[20])
    var
        Customer: Record Customer;
    begin
        Customer.Get(CustomerNo);
    end;
}
