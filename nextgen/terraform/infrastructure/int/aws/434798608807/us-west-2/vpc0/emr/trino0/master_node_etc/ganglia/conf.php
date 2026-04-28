<?php

#
# /etc/ganglia/conf.php
#
# You can use this file to override default settings.
#
# For a list of available options, see /usr/share/ganglia/conf_default.php
#
$conf['time_ranges'] = array(
  'hour'  => 3600,
  '2hr'   => 7200,
  '4hr'   => 14400,
  'day'   => 86400,
  'week'  => 604800,
  'month' => 2419200,
  'year'  => 31449600,
);
$conf['ganglia_port'] = 8652;
$conf['rrdcached_socket'] = '/var/lib/ganglia/rrdcached/rrdcached.limited.sock';
$conf['auth_system'] = 'disabled';
$conf['default_optional_graph_size'] = 'xlarge';
?>
