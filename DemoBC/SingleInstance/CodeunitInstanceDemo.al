codeunit 50111 "Codeunit Instance Demo"
{
    trigger OnRun()
    var
        NormalA: Codeunit "Normal Counter";
        NormalB: Codeunit "Normal Counter";
        SharedA: Codeunit "SingleInstance Counter";
        SharedB: Codeunit "SingleInstance Counter";
        A: Integer;
        B: Integer;
        C: Integer;
        D: Integer;
    begin
        A := NormalA.GetNext();
        B := NormalB.GetNext();
        SharedA.Reset();
        C := SharedA.GetNext();
        D := SharedB.GetNext();
        SharedA.Reset();
        Message('Normal A: %1, Normal B: %2\SingleInstance A: %3, SingleInstance B: %4', A, B, C, D);
    end;
}
