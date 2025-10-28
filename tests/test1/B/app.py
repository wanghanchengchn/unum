from time import sleep

def lambda_handler(event, context):
    data = event

    sleep(5)

    return f'{data}-B'
