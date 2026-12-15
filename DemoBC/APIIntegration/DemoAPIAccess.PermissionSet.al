namespace DefaultPublisher.DemoBC;

permissionset 50122 "Demo API Access"
{
    Assignable = true;
    Caption = 'Demo Integration API Access';

    Permissions = tabledata "Demo Integration Request" = RIMD;
}
