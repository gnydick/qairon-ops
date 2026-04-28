import multiprocessing

bind = "0.0.0.0:5001"
worker_class = 'gevent'
workers = multiprocessing.cpu_count() * 2 + 1
wsgi_app = "app:app"
reload = False
logger_class = 'gunicorn.glogging.Logger'
loglevel = 'warning'


def pre_request(worker, req):
    req.headers.append(tuple(['X-FORWARDED-PROTO', 'https']))
    for header in req.headers:
        worker.log.debug(header)
