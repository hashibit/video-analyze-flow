import asyncio
from workflow_worker.interfaces.cli.worker import Worker

ThreadNum = 4


async def main():
    worker = Worker()
    tasks = [asyncio.create_task(worker.send_heartbeat(), name="heartbeat")]
    tasks += [
        asyncio.create_task(worker.schedule_jobs(i), name=f"schedule-{i}")
        for i in range(ThreadNum)
    ]
    done, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_EXCEPTION)

    # 任一任务异常时，取消其余任务并以非零状态退出，
    # 由外部 supervisor（如 docker restart 策略）重启整个 worker。
    for task in pending:
        task.cancel()
    await asyncio.gather(*pending, return_exceptions=True)

    for task in done:
        exc = task.exception()
        if exc is not None:
            worker.logger.error(f"task '{task.get_name()}' crashed, worker exiting: {exc!r}")
            raise exc


if __name__ == "__main__":
    asyncio.run(main())
