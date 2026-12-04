# Class snippetbin
#
# Configures the application tier (backend + frontend) on top of the
# infrastructure Terraform created (network, MongoDB, Redis).
#
# Every resource is idempotent: a second run reports no changes, and if a
# container was stopped or deleted, Puppet puts it back (drift correction).
class snippetbin (
  String  $network        = 'pastebin_network',
  String  $backend_image  = 'void2406/snippetbin-backend:latest',
  String  $frontend_image = 'void2406/snippetbin-frontend:latest',
  Integer $backend_port   = 5050,
  Integer $frontend_port  = 3000,
) {

  Exec {
    path      => ['/usr/local/bin', '/usr/bin', '/bin'],
    provider  => shell,
    logoutput => on_failure,
  }

  # ---- Directory + info file (shows Puppet's file/template resources) ----
  file { '/opt/snippetbin':
    ensure => directory,
  }

  file { '/opt/snippetbin/deployment-info.txt':
    ensure  => file,
    content => epp('snippetbin/deployment-info.epp', {
      'network'        => $network,
      'backend_image'  => $backend_image,
      'frontend_image' => $frontend_image,
      'backend_port'   => $backend_port,
      'frontend_port'  => $frontend_port,
    }),
    require => File['/opt/snippetbin'],
  }

  # ---- Pre-flight checks (only run their command, i.e. fail, when broken) ----
  exec { 'docker_reachable':
    command => "echo 'ERROR: cannot reach the Docker daemon (is the socket mounted?)' >&2; exit 1",
    unless  => 'docker info > /dev/null 2>&1',
  }

  exec { 'network_exists':
    command => "echo 'ERROR: network ${network} not found - run terraform apply first' >&2; exit 1",
    unless  => "docker network inspect ${network} > /dev/null 2>&1",
    require => Exec['docker_reachable'],
  }

  # ---- Backend ----
  exec { 'pull_backend_image':
    command => "docker pull ${backend_image}",
    unless  => "docker image inspect ${backend_image} > /dev/null 2>&1",
    timeout => 600,
    require => Exec['network_exists'],
  }

  exec { 'run_backend':
    command => "docker rm -f pastebin_backend > /dev/null 2>&1; docker run -d --name pastebin_backend --network ${network} --network-alias backend --restart unless-stopped -p ${backend_port}:5050 -e PORT=5050 -e NODE_ENV=production -e BASE_URL=http://localhost:${backend_port} -e MONGO_URI=mongodb://mongodb:27017/pastebin-db -e REDIS_URL=redis://redis:6379 -e RATE_LIMIT_WINDOW_MS=900000 -e RATE_LIMIT_MAX=100 ${backend_image}",
    unless  => "docker inspect -f '{{.State.Running}}' pastebin_backend 2>/dev/null | grep -qx true",
    require => Exec['pull_backend_image'],
  }

  # ---- Frontend (Nginx proxies /api to the 'backend' alias) ----
  exec { 'pull_frontend_image':
    command => "docker pull ${frontend_image}",
    unless  => "docker image inspect ${frontend_image} > /dev/null 2>&1",
    timeout => 600,
    require => Exec['network_exists'],
  }

  exec { 'run_frontend':
    command => "docker rm -f pastebin_frontend > /dev/null 2>&1; docker run -d --name pastebin_frontend --network ${network} --restart unless-stopped -p ${frontend_port}:80 ${frontend_image}",
    unless  => "docker inspect -f '{{.State.Running}}' pastebin_frontend 2>/dev/null | grep -qx true",
    require => [Exec['pull_frontend_image'], Exec['run_backend']],
  }
}
