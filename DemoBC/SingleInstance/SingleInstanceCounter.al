codeunit 50110 "SingleInstance Counter"
{
    SingleInstance = true;

    var
        Counter: Integer;

    procedure GetNext(): Integer
    begin
        Counter += 1;
        exit(Counter);
    end;

    procedure Reset()
    begin
        Counter := 0;
    end;
}
