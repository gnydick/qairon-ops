import multiprocessing

bind = "0.0.0.0:5001"
worker_class = 'gevent'
workers = multiprocessing.cpu_count() * 2 + 1
wsgi_app = "app:app"
reload = True
logger_class = 'gunicorn.glogging.Logger'
loglevel = 'info'


def pre_request(worker, req):
    for header in req.headers:
        worker.log.debug(header)
