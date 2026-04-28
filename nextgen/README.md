# DEPLOYMENT_TARGET_BIN MIGRATION

## data table for mapping stack+env to deployment_target_bin name
```
mapping = {
    'dev':
        {
            'mwebbdev:stuff': 'default',
            'qairon:astral': 'dev',
            'qairon:demo': 'default',
            'qairon:gameserver': 'dev',
            'qairon:playground': 'devplay',
            'qairon:testing': 'dev',
            'qairon:unreal': 'dev',
            'k8s:kube-system': 'sys',
            'kube:system': 'sys',
            'qairon:automation': 'default',
            'qairon:cicd': 'default',
            'qairon:devtools': 'default',
            'qairon:infra': 'default',
            'qairon:monitoring': 'default',
            'qairon:resources': 'default',
            'qairon:security': 'default',
            'qairon:services': 'dev'
        },
    'docs':
        {
            'app_for_docs:stack': 'default',
            'mwebbdev:stuff': 'default',
            'qairon:demo': 'default'
        },
    'prod':
        {
            'k8s:kube-system': 'sys',
            'kube:system': 'sys',
            'qairon:automation': 'default',
            'qairon:cicd': 'default',
            'qairon:devtools': 'default',
            'qairon:infra': 'default',
            'qairon:monitoring': 'default',
            'qairon:resources': 'default',
            'qairon:security': 'default',
            'qairon:services': 'qaironprod',
            'qairon:astral': 'qaironprod',
            'qairon:gameserver': 'qaironprod',
            'qairon:testing': 'qaironprod'
        },
    'perf':
        {
            'k8s:kube-system': 'sys',
            'kube:system': 'sys',
            'qairon:automation': 'default',
            'qairon:cicd': 'default',
            'qairon:devtools': 'default',
            'qairon:infra': 'default',
            'qairon:monitoring': 'default',
            'qairon:resources': 'default',
            'qairon:security': 'default',
            'qairon:services': 'qaironperf',
            'qairon:gameserver': 'qaironperf',
            'qairon:testing': 'qaironperf'

        },
    'int':
        {
            'qairon:gameserver': 'qairondev',
            'qairon:testing': 'qairondev',
            'k8s:kube-system': 'sys',
            'kube:system': 'sys',
            'qairon:automation': 'default',
            'qairon:cicd': 'default',
            'qairon:devtools': 'default',
            'qairon:infra': 'default',
            'qairon:monitoring': 'default',
            'qairon:resources': 'default',
            'qairon:security': 'default',
            'qairon:services': 'qairondev'

        },
    'infra':
        {
            'k8s:kube-system': 'sys',
            'kube:system': 'sys',
            'qairon:automation': 'default',
            'qairon:cicd': 'default',
            'qairon:devtools': 'default',
            'qairon:infra': 'default',
            'qairon:monitoring': 'default',
            'qairon:resources': 'default',
            'qairon:security': 'default',

        },
    'legacy':
        {
            'qairon:astral': 'default',
            'qairon:cicd': 'default',
            'qairon:gameserver': 'default',
            'qairon:playground': 'default',
            'qairon:services': 'default'
        }

}
```