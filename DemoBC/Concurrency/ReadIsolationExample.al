// Requires runtime 11.0 or later.
// Choose an unused object ID in your extension.
codeunit 50191 "Read Isolation Example"
{
    procedure ReadCustomer(CustomerNo: Code[20]): Text[100]
    var
        Customer: Record Customer;
    begin
        // Read only committed data. This does not guarantee repeatable reads.
        Customer.ReadIsolation := IsolationLevel::ReadCommitted;
        if Customer.Get(CustomerNo) then
            exit(Customer.Name);
    end;

    procedure UpdateCustomerName(CustomerNo: Code[20]; NewName: Text[100])
    var
        Customer: Record Customer;
    begin
        // Request update locks for reads on this record instance.
        Customer.ReadIsolation := IsolationLevel::UpdLock;
        Customer.Get(CustomerNo);
        Customer.Validate(Name, NewName);
        Customer.Modify(true);
        // The caller controls the transaction boundary.
        // Do not call Commit() here merely to release locks.
    end;

    procedure CountCustomers(): Integer
    var
        Customer: Record Customer;
    begin
        // Dirty reads are possible; use only when approximate data is acceptable.
        Customer.ReadIsolation := IsolationLevel::ReadUncommitted;
        exit(Customer.Count());
    end;
}
