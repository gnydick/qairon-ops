# find . -type l ! -exec test -e {}  \; -print

ln -sf ../../../../templates/modules/aws/data/global.tf ./legacyint/407733091588/backend/data-global.tf
ln -sf ../../../../templates/modules/aws/data/global.tf ./legacydev/661959915760/backend/data-global.tf
ln -sf ../../../../templates/modules/aws/data/global.tf ./dev/702861675511/backend/data-global.tf

 ln -fs ../../../../../../../../../../../../templates/modules/aws/data/remote-state/vpc.tf remote-state-vpc.tf

 ln -fs ../../../../../../../../../../../../templates/modules/aws/data/global.tf data-global.tf