codeunit 50109 "Normal Counter"
{
    var
        Counter: Integer;

    procedure GetNext(): Integer
    begin
        Counter += 1;
        exit(Counter);
    end;
}
