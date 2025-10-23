module contract::contract {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use sui::event;
    use sui::clock::{Self, Clock};
    use sui::table::{Self, Table};
    use std::string::{Self, String};
    use std::vector;

    // const EMessageTooLong: u64 = 0;
    // const EMessageEmpty: u64 = 1;
    // const EAuthorEmpty: u64 = 2;

    
    public struct Message has store {
        id: u64,
        content: String,
        author: String,
        timestamp: u64,
    }


    public struct Guestbook has key {
        id: UID,
        messages: Table<u64, Message>,
        next_message_id: u64,
    }

            
    public struct MessagePosted has copy, drop {
        message_id: u64,
        author: String,
        content: String,
        timestamp: u64,
    }

    public fun init(ctx: &mut TxContext) {
        let guestbook = Guestbook {
            id: object::new(ctx),
            messages: table::new(ctx),
            next_message_id: 0,
        };
        
        transfer::share_object(guestbook);
    }

    public fun post_message(
        guestbook: &mut Guestbook,
        content: vector<u8>,
        author: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(vector::length(&content) > 0, EMessageEmpty);
        assert!(vector::length(&content) <= 1000, EMessageTooLong);
        assert!(vector::length(&author) > 0, EAuthorEmpty);
        assert!(vector::length(&author) <= 100, EAuthorEmpty);

        let content_string = string::utf8(content);
        let author_string = string::utf8(author);

        let timestamp = clock::timestamp_ms(clock);

        let message = Message {
            id: guestbook.next_message_id,
            content: content_string,
            author: author_string,
            timestamp,
        };

        table::add(&mut guestbook.messages, guestbook.next_message_id, message);

        event::emit(MessagePosted {
            message_id: guestbook.next_message_id,
            author: string::bytes(&author_string),
            content: string::bytes(&content_string),
            timestamp,
        });

        guestbook.next_message_id = guestbook.next_message_id + 1;
    }

    public fun get_message(guestbook: &Guestbook, message_id: u64): &Message {
        table::borrow(&guestbook.messages, message_id)
    }

    public fun get_message_count(guestbook: &Guestbook): u64 {
        guestbook.next_message_id
    }

    public fun message_exists(guestbook: &Guestbook, message_id: u64): bool {
        table::contains(&guestbook.messages, message_id)
    }

    
    public fun get_message_content(guestbook: &Guestbook, message_id: u64): String {
        let message = table::borrow(&guestbook.messages, message_id);
        message.content
    }

    public fun get_message_author(guestbook: &Guestbook, message_id: u64): String {
        let message = table::borrow(&guestbook.messages, message_id);
        message.author
    }

    public fun get_message_timestamp(guestbook: &Guestbook, message_id: u64): u64 {
        let message = table::borrow(&guestbook.messages, message_id);
        message.timestamp
    }
}
