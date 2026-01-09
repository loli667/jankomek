from pymongo import ReturnDocument


async def next_int_id(db, sequence_name: str) -> int:
    doc = await db["counters"].find_one_and_update(
        {"_id": sequence_name},
        {"$inc": {"seq": 1}},
        upsert=True,
        return_document=ReturnDocument.AFTER,
    )
    return int(doc["seq"])
