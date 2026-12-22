@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # Jenkins console output is the point of these scripts
        'PSAvoidUsingWriteHost',
        # Jenkins passes passwords as plain parameters today
        'PSAvoidUsingPlainTextForPassword',
        'PSAvoidUsingUsernameAndPasswordParams'
    )
}
